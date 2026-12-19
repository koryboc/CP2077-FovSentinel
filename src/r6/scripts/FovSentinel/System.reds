public class FovSentinelTick extends DelayCallback {
	public let m_system: wref<FovSentinelSystem>;

	public func Call() -> Void {
		if IsDefined(this.m_system) {
			this.m_system.OnTick();
		}
	}
}

public class FovSentinelFadeTick extends DelayCallback {
	public let m_system: wref<FovSentinelSystem>;

	public func Call() -> Void {
		if IsDefined(this.m_system) {
			this.m_system.OnFadeTick();
		}
	}
}

public class FovSentinelService extends ScriptableService {
	private persistent let m_lastLocked: Bool;

	public static func Get() -> ref<FovSentinelService> {
		return GameInstance.GetScriptableServiceContainer().GetService(n"FovSentinelService") as FovSentinelService;
	}

	public func GetLastLocked() -> Bool = this.m_lastLocked;

	public func SetLastLocked(locked: Bool) -> Void {
		this.m_lastLocked = locked;
	}
}

public class FovSentinelSystem extends ScriptableSystem {
	private let m_enabled: Bool;
	private let m_owner: ref<FovControlOwner>;
	private let m_fppCam: ref<FovControlCamera>;
	private let m_tppCam: ref<FovControlCamera>;
	private let m_braindanceCam: ref<FovControlCamera>;
	private let m_config: ref<FovSentinelConfig>;
	private let m_automationConfig: ref<FovSentinelConfig>;
	private let m_hud: ref<FovSentinelHud>;
	private let m_hudFadeIn: Bool;
	private let m_hudWaitTicks: Int32;
	private let m_minimapAttached: Bool;
	private let m_tick: ref<FovSentinelTick>;
	private let m_fadeTick: ref<FovSentinelFadeTick>;
	private let m_running: Bool;
	private let m_scheduled: Bool;
	private let m_startupTicks: Int32;
	private let m_panelVisible: Bool;
	private let m_lastRequested: Float;
	private let m_inMenu: Bool;
	private let m_inPhotoMode: Bool;
	private let m_inBraindance: Bool;
	private let m_suspended: Bool;
	private let m_menuListener: ref<CallbackHandle>;
	private let m_photoModeListener: ref<CallbackHandle>;
	private let m_braindanceListener: ref<CallbackHandle>;
	private let m_braindanceHandled: Bool;
	private let m_wasBraindancePlayback: Bool;
	private let m_wasBraindanceWanted: Bool;
	private let m_wasOnFoot: Bool;
	private let m_wasInScene: Bool;
	private let m_sceneLocked: Bool;
	private let m_wasLockWanted: Bool;
	private let m_situationLocked: Bool;
	private let m_viewReleased: Bool;
	private let m_viewReleasedAtTV: Bool;
	private let m_viewHandled: Bool;
	private let m_viewSeen: Bool;
	private let m_atMirror: Bool;
	private let m_afterViewTicks: Int32;
	private let m_fadeActive: Bool;
	private let m_fadeAtTV: Bool;
	private let m_fadeLocking: Bool;
	private let m_fadeStart: Float;
	private let m_fadeTarget: Float;
	private let m_fadeBegin: Float;

	public static func Get(game: GameInstance) -> ref<FovSentinelSystem> {
		let container = GameInstance.GetScriptableSystemsContainer(game);
		return IsDefined(container) ? container.Get(n"FovSentinelSystem") as FovSentinelSystem : null;
	}

	private func OnAttach() -> Void {
		this.m_config = new FovSentinelConfig();
		this.m_panelVisible = this.m_config.panelEnabled;
		ModSettings.RegisterListenerToModifications(this);

		this.m_hud = new FovSentinelHud();
		this.m_tick = new FovSentinelTick();
		this.m_tick.m_system = this;
		this.m_fadeTick = new FovSentinelFadeTick();
		this.m_fadeTick.m_system = this;

		this.m_enabled = FovControl.IsPatchingAllowed();
		if !this.m_enabled {
			FTLog("[FovSentinel] " + GetLocalizedTextByKey(n"FovSentinel-Log-ModuleMissing"));
			return;
		}

		this.m_owner = FovControl.Init("FovSentinel");
		this.m_fppCam = this.m_owner.FPP();
		this.m_tppCam = this.m_owner.TPP();
		this.m_braindanceCam = this.m_owner.BD();

		FTLog("[FovSentinel] " + GetLocalizedTextByKey(n"FovSentinel-Log-ModuleInit"));
	}

	private func OnDetach() -> Void {
		this.m_running = false;
		this.m_fadeActive = false;
		this.m_hud.Detach();
	}

	public cb func OnModSettingsChange() -> Void {
		let previous = this.m_config;
		this.m_config = new FovSentinelConfig();
		this.m_panelVisible = this.m_config.panelEnabled;
		this.m_hud.Detach();
		this.ApplySettingsRange(previous.settingsRangeEnabled);
	}

	public func OnPlayerAttached(player: ref<PlayerPuppet>) -> Void {
		if !this.m_enabled {
			this.ShowMessage(GetLocalizedTextByKey(n"FovSentinel-Message-Incompatible"), SimpleMessageType.Negative);
			return;
		}

		this.ApplySettingsRange(this.m_config.settingsRangeEnabled);

		player.RegisterInputListener(this, n"FovSentinel_LockToggle");
		player.RegisterInputListener(this, n"FovSentinel_LockOn");
		player.RegisterInputListener(this, n"FovSentinel_LockOff");
		player.RegisterInputListener(this, n"FovSentinel_PanelToggle");

		let blackboards = GameInstance.GetBlackboardSystem(this.GetGameInstance());
		let ui = blackboards.Get(GetAllBlackboardDefs().UI_System);
		if IsDefined(ui) && !IsDefined(this.m_menuListener) {
			this.m_menuListener = ui.RegisterListenerBool(GetAllBlackboardDefs().UI_System.IsInMenu, this, n"OnMenuChanged");
		}
		let photoMode = blackboards.Get(GetAllBlackboardDefs().PhotoMode);
		if IsDefined(photoMode) && !IsDefined(this.m_photoModeListener) {
			this.m_photoModeListener = photoMode.RegisterListenerBool(GetAllBlackboardDefs().PhotoMode.IsActive, this, n"OnPhotoModeChanged");
		}
		let braindance = blackboards.Get(GetAllBlackboardDefs().Braindance);
		if IsDefined(braindance) && !IsDefined(this.m_braindanceListener) {
			this.m_braindanceListener = braindance.RegisterListenerBool(GetAllBlackboardDefs().Braindance.IsActive, this, n"OnBraindanceChanged");
		}

		this.m_lastRequested = -1.0;
		this.m_hudFadeIn = true;
		if !this.m_minimapAttached {
			this.m_hudWaitTicks = 50;
		}
		this.m_startupTicks = 10;
		this.m_wasOnFoot = false;
		this.m_wasInScene = false;
		this.m_wasLockWanted = false;
		this.m_viewHandled = false;
		this.m_atMirror = false;
		this.m_automationConfig = this.m_config;
		this.m_inMenu = false;
		this.m_inPhotoMode = false;
		this.m_inBraindance = this.IsInBraindance();
		this.m_braindanceHandled = false;
		this.m_suspended = false;
		this.ResetAutomation();
		this.m_running = true;
		if !this.m_scheduled {
			this.ScheduleTick();
		}
	}

	public func OnPlayerDetached(player: ref<PlayerPuppet>) -> Void {
		if IsDefined(player) {
			player.UnregisterInputListener(this);
		}
		let blackboards = GameInstance.GetBlackboardSystem(this.GetGameInstance());
		if IsDefined(this.m_menuListener) {
			let ui = blackboards.Get(GetAllBlackboardDefs().UI_System);
			if IsDefined(ui) {
				ui.UnregisterListenerBool(GetAllBlackboardDefs().UI_System.IsInMenu, this.m_menuListener);
			}
			this.m_menuListener = null;
		}
		if IsDefined(this.m_photoModeListener) {
			let photoMode = blackboards.Get(GetAllBlackboardDefs().PhotoMode);
			if IsDefined(photoMode) {
				photoMode.UnregisterListenerBool(GetAllBlackboardDefs().PhotoMode.IsActive, this.m_photoModeListener);
			}
			this.m_photoModeListener = null;
		}
		if IsDefined(this.m_braindanceListener) {
			let braindance = blackboards.Get(GetAllBlackboardDefs().Braindance);
			if IsDefined(braindance) {
				braindance.UnregisterListenerBool(GetAllBlackboardDefs().Braindance.IsActive, this.m_braindanceListener);
			}
			this.m_braindanceListener = null;
		}
		this.m_running = false;
		this.m_fadeActive = false;
		this.m_minimapAttached = false;
		this.m_hud.Detach();
	}

	public func OnMinimapAttached() -> Void {
		if this.m_minimapAttached {
			return;
		}
		this.m_minimapAttached = true;
		this.m_hudWaitTicks = 15;
	}

	protected cb func OnAction(action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
		if !ListenerAction.IsButtonJustReleased(action) {
			return false;
		}

		let name = ListenerAction.GetName(action);
		if NotEquals(name, n"FovSentinel_PanelToggle") {
			this.StopFade(true);
		}
		if Equals(name, n"FovSentinel_LockToggle") {
			let locked = this.ToggleLock();
			this.Alert(locked ? this.LockedMessage() : GetLocalizedTextByKey(n"FovSentinel-Message-Unlocked"), locked);
		} else if Equals(name, n"FovSentinel_LockOn") {
			if this.Lock() {
				this.Alert(this.LockedMessage(), true);
			}
		} else if Equals(name, n"FovSentinel_LockOff") {
			if this.Unlock() {
				this.Alert(GetLocalizedTextByKey(n"FovSentinel-Message-Unlocked"), false);
			}
		} else if Equals(name, n"FovSentinel_PanelToggle") {
			this.m_panelVisible = !this.m_panelVisible;
			return false;
		}
		this.ResetAutomation();
		this.RememberLockState();
		return false;
	}

	protected cb func OnMenuChanged(inMenu: Bool) -> Bool {
		this.m_inMenu = inMenu;
		this.UpdateSuspension();
		return false;
	}

	protected cb func OnPhotoModeChanged(active: Bool) -> Bool {
		this.m_inPhotoMode = active;
		if !active {
			this.m_wasOnFoot = false;
		}
		this.UpdateSuspension();
		return false;
	}

	protected cb func OnBraindanceChanged(active: Bool) -> Bool {
		this.m_inBraindance = active;
		if !this.m_enabled {
			return false;
		}
		if active {
			this.StopFade(false);
		} else {
			this.HandBackBraindanceLock();
		}
		this.m_braindanceHandled = false;
		return false;
	}

	private func ShouldSuspend() -> Bool = this.m_inMenu || this.m_inPhotoMode;

	private func UpdateSuspension() -> Void {
		if !this.m_enabled {
			return;
		}
		if this.ShouldSuspend() {
			this.StopFade(false);
			if this.m_owner.HoldsLock() {
				this.m_suspended = this.Unlock();
			}
		} else if this.m_suspended {
			this.m_suspended = false;
			this.Lock();
		}
	}

	public func IsLocked() -> Bool = this.m_enabled && FovControl.IsLocked();

	public func IsTPP() -> Bool {
		let player = GetPlayer(this.GetGameInstance());
		if !IsDefined(player) {
			return false;
		}
		let manager = player.FindVehicleCameraManager();
		return IsDefined(manager) && manager.IsTPPActive();
	}

	public func GetCam() -> ref<FovControlCamera> {
		if !this.m_enabled {
			return null;
		}
		if this.m_inBraindance && IsDefined(this.m_braindanceCam) && IsDefined(this.m_braindanceCam.GetComponent()) {
			return this.m_braindanceCam;
		}
		if IsDefined(this.m_tppCam) && this.IsTPP() && IsDefined(this.m_tppCam.GetComponent()) {
			return this.m_tppCam;
		}
		return this.m_fppCam;
	}

	public func GetShownFOV(display: Bool) -> Float {
		let cam = this.GetCam();
		if !IsDefined(cam) {
			return 0.0;
		}

		let fov: Float;
		if this.IsLocked() {
			fov = display ? cam.GetLockedDisplayFOV() : cam.GetLockedFOV();
		} else {
			fov = display ? cam.GetDisplayFOV() : cam.GetFOV();
		}
		return fov > 0.0 ? fov : 0.0;
	}

	public func GetRequestedFOV(display: Bool) -> Float {
		let cam = this.GetCam();
		if !IsDefined(cam) || !this.IsLocked() {
			return -1.0;
		}
		let fov = display ? cam.GetRequestedDisplayFOV() : cam.GetRequestedFOV();
		return fov >= 0.0 ? fov : -1.0;
	}

	public func GetSuppressedFOV(display: Bool) -> Float {
		let cam = this.GetCam();
		if !IsDefined(cam) || !this.IsLocked() {
			return -1.0;
		}
		let fov = display ? cam.GetSuppressedDisplayFOV() : cam.GetSuppressedFOV();
		return fov >= 0.0 ? fov : -1.0;
	}

	private func GetSettingsFOV() -> Float {
		let settings = GameInstance.GetSettingsSystem(this.GetGameInstance());
		if !IsDefined(settings) {
			return -1.0;
		}

		let configVar = settings.GetVar(n"/graphics/basic", n"FieldOfView");
		let floatVar = configVar as ConfigVarFloat;
		if IsDefined(floatVar) {
			return floatVar.GetValue();
		}
		let intVar = configVar as ConfigVarInt;
		if IsDefined(intVar) {
			return Cast<Float>(intVar.GetValue());
		}
		return -1.0;
	}

	private func ApplySettingsRange(wasEnabled: Bool) -> Void {
		if !this.m_enabled || FovControl.GetSettingsFOVMax() < 0.0 {
			return;
		}

		if !this.m_config.settingsRangeEnabled {
			if wasEnabled {
				if FovControl.ResetSettingsFOVRange() {
					this.ClampSettingsFOVValue();
				} else {
					this.Error(GetLocalizedTextByKey(n"FovSentinel-Log-RangeFailed"));
				}
			}
			return;
		}

		if wasEnabled && !FovControl.IsSettingsFOVRangeConfigured() {
			this.DisableSettingsRange();
			return;
		}

		let min = Cast<Float>(this.m_config.settingsRangeMin);
		let max = Cast<Float>(this.m_config.settingsRangeMax);
		if AbsF(FovControl.GetSettingsFOVMin() - min) < 0.01 && AbsF(FovControl.GetSettingsFOVMax() - max) < 0.01 {
			return;
		}

		let value = this.GetSettingsFOV();
		let applied = value > 0.0 ? FovControl.SetSettingsFOVRange(min, max, value) : FovControl.SetSettingsFOVRange(min, max);
		if !applied {
			this.Error(GetLocalizedTextByKey(n"FovSentinel-Log-RangeFailed"));
		}
	}

	private func DisableSettingsRange() -> Void {
		for configVar in ModSettings.GetVars(n"FovSentinel-Mod", n"FovSentinel-Category-SettingsRange") {
			let boolVar = configVar as ModConfigVarBool;
			if IsDefined(boolVar) && Equals(boolVar.GetName(), n"settingsRangeEnabled") {
				boolVar.SetValue(false);
				ModSettings.AcceptChanges();
				return;
			}
		}
	}

	private func ClampSettingsFOVValue() -> Void {
		let value = this.GetSettingsFOV();
		let min = FovControl.GetSettingsFOVMin();
		let max = FovControl.GetSettingsFOVMax();
		if value < 0.0 || min < 0.0 || max < 0.0 {
			return;
		}
		if value > max {
			this.SetSettingsFOVValue(max);
		} else if value < min {
			this.SetSettingsFOVValue(min);
		}
	}

	private func SetSettingsFOVValue(value: Float) -> Void {
		let settings = GameInstance.GetSettingsSystem(this.GetGameInstance());
		let fovVar = IsDefined(settings) ? settings.GetVar(n"/graphics/basic", n"FieldOfView") as ConfigVarFloat : null;
		if !IsDefined(fovVar) {
			return;
		}

		fovVar.SetValue(value);
		if settings.NeedsConfirmation() {
			settings.ConfirmChanges();
		}
	}

	private func ForceSettingsFOV() -> Bool {
		let cam = this.GetCam();
		if !IsDefined(cam) {
			return false;
		}

		let value = this.GetSettingsFOV();
		if value <= 0.0 {
			return false;
		}
		value = Cast<Float>(FovSentinelRound(value));

		if this.m_config.exclusiveLockControl {
			for owner in FovControl.GetLockOwners() {
				if NotEquals(owner, this.m_owner.GetId()) {
					FovControl.Unlock(owner);
				}
			}
		}

		if AbsF(this.GetShownFOV(true) - value) < 0.0001 {
			return false;
		}
		return cam.ForceDisplayFOV(value);
	}

	public func Lock() -> Bool {
		if !this.m_enabled {
			return false;
		}
		if this.m_owner.HoldsLock() {
			return true;
		}
		if !this.TakeLock() {
			return false;
		}
		this.ForceSettingsFOV();
		return true;
	}

	private func TakeLock() -> Bool {
		if this.m_owner.Lock() {
			return true;
		}
		this.Error(GetLocalizedTextByKey(n"FovSentinel-Log-LockFailed"));
		return false;
	}

	public func Unlock() -> Bool {
		if !this.m_enabled {
			return false;
		}
		if !this.m_owner.HoldsLock() {
			return true;
		}
		if !this.m_owner.Unlock() {
			this.Error(GetLocalizedTextByKey(n"FovSentinel-Log-UnlockFailed"));
			return false;
		}
		return true;
	}

	public func ToggleLock() -> Bool {
		if !this.m_enabled {
			return false;
		}
		if this.m_owner.ToggleLock() && this.m_owner.HoldsLock() {
			this.ForceSettingsFOV();
		}
		return this.m_owner.HoldsLock();
	}

	private func RememberLockState() -> Void {
		let service = FovSentinelService.Get();
		if IsDefined(service) && this.m_enabled {
			service.SetLastLocked(this.m_owner.HoldsLock());
		}
	}

	public func OnTick() -> Void {
		this.m_scheduled = false;
		if !this.m_running {
			return;
		}
		if this.RunStartup() && !this.ShouldSuspend() {
			if this.m_inBraindance {
				this.RunBraindanceAutomation();
			} else {
				this.RunAutomation();
			}
		}
		this.UpdateHud();
		this.ScheduleTick();
	}

	private func ScheduleTick() -> Void {
		let delaySystem = GameInstance.GetDelaySystem(this.GetGameInstance());
		if !IsDefined(delaySystem) {
			return;
		}
		delaySystem.DelayCallback(this.m_tick, 0.1, false);
		this.m_scheduled = true;
	}

	private func RunStartup() -> Bool {
		if this.m_startupTicks <= 0 {
			return true;
		}
		this.m_startupTicks -= 1;
		if this.m_startupTicks > 0 {
			return false;
		}

		let cam = this.GetCam();
		if !IsDefined(cam) || !IsDefined(cam.GetComponent()) {
			this.m_startupTicks = 5;
			return false;
		}

		let service = FovSentinelService.Get();
		let restore = IsDefined(service) && service.GetLastLocked();
		if Equals(this.m_config.autoLock, FovSentinelAutoLock.Always) || (Equals(this.m_config.autoLock, FovSentinelAutoLock.RestoreLast) && restore) {
			this.Lock();
		}
		return true;
	}

	private func RunAutomation() -> Void {
		let game = this.GetGameInstance();
		let player = GetPlayer(game);
		if !IsDefined(player) {
			return;
		}

		let inScene = this.IsInScene(player);
		let inVehicle = VehicleComponent.IsMountedToVehicle(game, player);
		let onFoot = !inVehicle && !inScene && !this.IsInWorkspot(player);

		this.RunSceneAutomation(player, inScene);
		this.RunViewAutomation(player, inScene);
		this.RunSituationAutomation(player);
		this.RunOnFootAutomation(onFoot);
		this.ApplyChangedAutomation(inScene, onFoot);
	}

	private func RunBraindanceAutomation() -> Void {
		let playback = this.IsBraindancePlayback();
		let wanted = playback ? this.m_config.autoLockInBraindancePlayback : this.m_config.autoLockInBraindanceEditing;
		if this.m_braindanceHandled && Equals(playback, this.m_wasBraindancePlayback) && Equals(wanted, this.m_wasBraindanceWanted) {
			return;
		}

		this.m_braindanceHandled = true;
		this.m_wasBraindancePlayback = playback;
		this.m_wasBraindanceWanted = wanted;
		if wanted {
			this.Lock();
		} else {
			this.Unlock();
		}
	}

	private func HandBackBraindanceLock() -> Void {
		let held = this.m_owner.HoldsLock();
		this.ResetAutomation();
		this.m_viewHandled = false;
		this.m_wasInScene = false;
		this.m_wasOnFoot = false;
		this.m_situationLocked = held;
		this.m_wasLockWanted = held;
	}

	private func RunSceneAutomation(player: ref<PlayerPuppet>, inScene: Bool) -> Void {
		let config = this.m_config;
		if NotEquals(inScene, this.m_wasInScene) {
			this.m_wasInScene = inScene;
			if inScene && config.autoLockInScenes && this.m_situationLocked {
				this.m_situationLocked = false;
				this.m_sceneLocked = true;
			} else if inScene && config.autoLockInScenes && !this.m_owner.HoldsLock() {
				this.m_sceneLocked = this.m_afterViewTicks > 0 ? this.LockFaded() : this.Lock();
				this.m_afterViewTicks = 0;
			} else if !inScene {
				this.m_viewHandled = false;
				this.StopFade(true);
				if config.resetSceneOverride {
					this.ResetSceneOverride();
				}
				if this.m_viewReleased {
					this.m_viewReleased = false;
					this.m_afterViewTicks = 20;
					if this.m_sceneLocked {
						this.m_sceneLocked = false;
					} else {
						this.LockFaded();
					}
				} else if this.m_sceneLocked {
					this.m_sceneLocked = false;
					if this.IsSituationLockWanted(player) {
						this.m_situationLocked = true;
					} else {
						this.Unlock();
					}
				}
			}
		}

		if !inScene && this.m_afterViewTicks > 0 {
			this.m_afterViewTicks -= 1;
		}
	}

	private func RunViewAutomation(player: ref<PlayerPuppet>, inScene: Bool) -> Void {
		if !inScene {
			return;
		}

		if !this.m_viewHandled && this.IsCloseUpViewFOV(this.GetSuppressedFOV(false)) {
			let atTV = this.IsInWorkspot(player);
			let enabled = atTV ? this.m_config.autoUnlockAtTV : this.m_config.autoUnlockAtMirrors;
			if enabled {
				this.m_viewHandled = true;
				if this.m_owner.HoldsLock() {
					this.StartViewFade(atTV);
				}
			}
		}

		if this.m_viewReleased {
			let fov = this.IsLocked() ? this.GetSuppressedFOV(false) : this.GetShownFOV(false);
			if this.IsCloseUpViewFOV(fov) {
				this.m_viewSeen = true;
			} else if this.m_viewSeen && fov > 0.0 {
				this.m_viewReleased = false;
				this.m_viewSeen = false;
				this.m_viewHandled = false;
				this.LockFaded();
			}
		}
	}

	private func RunSituationAutomation(player: ref<PlayerPuppet>) -> Void {
		let wanted = this.IsSituationLockWanted(player);
		if Equals(wanted, this.m_wasLockWanted) {
			return;
		}

		this.m_wasLockWanted = wanted;
		if wanted && !this.m_owner.HoldsLock() {
			this.m_situationLocked = this.Lock();
		} else if !wanted && this.m_situationLocked {
			this.m_situationLocked = false;
			this.Unlock();
		}
	}

	private func IsSituationLockWanted(player: ref<PlayerPuppet>) -> Bool {
		let config = this.m_config;
		let weapon = this.GetWeaponKey(player);
		return (config.autoLockInCover && this.IsInCover(player))
			|| (config.autoLockWhileCarrying && IsNameValid(this.GetCarryingKey(player)))
			|| (config.autoLockWithMelee && Equals(weapon, n"FovSentinel-Text-Melee"))
			|| (config.autoLockWithRanged && Equals(weapon, n"FovSentinel-Text-Ranged"))
			|| (config.autoLockInCombat && this.IsInCombat(player))
			|| (config.autoLockWhileHacking && IsNameValid(this.GetHackingKey(player)))
			|| this.IsVehicleLockWanted(player)
			|| (config.autoLockAsJohnny && player.IsJohnnyReplacer());
	}

	private func IsVehicleLockWanted(player: ref<PlayerPuppet>) -> Bool {
		let vehicle = player.GetMountedVehicle();
		if !IsDefined(vehicle) {
			return false;
		}

		let config = this.m_config;
		let tpp = this.IsTPP();
		if Equals(vehicle.GetVehicleType(), gamedataVehicleType.Bike) {
			return tpp ? config.autoLockOnBikeTPP : config.autoLockOnBikeFPP;
		}
		return tpp ? config.autoLockInCarTPP : config.autoLockInCarFPP;
	}

	private func RunOnFootAutomation(onFoot: Bool) -> Void {
		if NotEquals(onFoot, this.m_wasOnFoot) {
			this.m_wasOnFoot = onFoot;
			if onFoot && this.m_config.autoLockOnFoot {
				this.Lock();
			} else if onFoot && this.m_config.autoSetFovOnFoot {
				this.ForceSettingsFOV();
			}
		}
	}

	private func ApplyChangedAutomation(inScene: Bool, onFoot: Bool) -> Void {
		let before = this.m_automationConfig;
		let config = this.m_config;
		this.m_automationConfig = config;
		if !IsDefined(before) {
			return;
		}

		if !before.autoLockInScenes && config.autoLockInScenes && inScene && !this.m_owner.HoldsLock() {
			this.m_sceneLocked = this.Lock();
		} else if before.autoLockInScenes && !config.autoLockInScenes && this.m_sceneLocked {
			this.m_sceneLocked = false;
			this.Unlock();
		}

		let mirrorOff = before.autoUnlockAtMirrors && !config.autoUnlockAtMirrors && !this.m_viewReleasedAtTV;
		let tvOff = before.autoUnlockAtTV && !config.autoUnlockAtTV && this.m_viewReleasedAtTV;
		if (mirrorOff || tvOff) && this.m_viewReleased {
			this.m_viewReleased = false;
			this.Lock();
		}

		if !before.autoLockOnFoot && config.autoLockOnFoot && onFoot {
			this.Lock();
		} else if !before.autoSetFovOnFoot && config.autoSetFovOnFoot && onFoot {
			this.ForceSettingsFOV();
		}
	}

	private func ResetAutomation() -> Void {
		this.m_sceneLocked = false;
		this.m_situationLocked = false;
		this.m_viewReleased = false;
		this.m_afterViewTicks = 0;
	}

	private func StartViewFade(atTV: Bool) -> Void {
		let start = this.GetShownFOV(false);
		let target = this.GetSuppressedFOV(false);
		if !this.StartFade(start, target, false) {
			this.ReleaseView(atTV);
			return;
		}
		this.m_fadeAtTV = atTV;
	}

	private func ReleaseView(atTV: Bool) -> Void {
		this.m_viewReleased = this.Unlock();
		this.m_viewReleasedAtTV = atTV;
		this.m_viewSeen = false;
	}

	private func LockFaded() -> Bool {
		if !this.m_enabled || this.m_owner.HoldsLock() {
			return this.Lock();
		}
		if !this.TakeLock() {
			return false;
		}
		let settings = this.GetSettingsFOV();
		let target = settings > 0.0 ? FovControl.ConvertFormat(Cast<Float>(FovSentinelRound(settings)), true) : -1.0;
		if !this.StartFade(this.GetShownFOV(false), target, true) {
			this.ForceSettingsFOV();
		}
		return true;
	}

	private func StartFade(start: Float, target: Float, locking: Bool) -> Bool {
		let delaySystem = GameInstance.GetDelaySystem(this.GetGameInstance());
		if !this.m_config.smoothViewTransitions || start <= 0.0 || target <= 0.0 || !IsDefined(delaySystem) {
			return false;
		}
		this.m_fadeActive = true;
		this.m_fadeLocking = locking;
		this.m_fadeStart = start;
		this.m_fadeTarget = target;
		this.m_fadeBegin = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance()));
		delaySystem.DelayCallback(this.m_fadeTick, 0.01, false);
		return true;
	}

	public func OnFadeTick() -> Void {
		if !this.m_fadeActive {
			return;
		}
		let elapsed = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance())) - this.m_fadeBegin;
		let t = MinF(1.0, MaxF(0.0, elapsed / (this.m_fadeLocking ? 1.5 : 0.5)));
		if !this.m_fadeLocking {
			let target = this.GetSuppressedFOV(false);
			if target > 0.0 {
				this.m_fadeTarget = target;
			}
		}
		let cam = this.GetCam();
		if IsDefined(cam) {
			let eased = this.m_fadeLocking ? t * t * (3.0 - 2.0 * t) : 1.0 - PowF(1.0 - t, 3.0);
			cam.ForceFOV(this.m_fadeStart + (this.m_fadeTarget - this.m_fadeStart) * eased);
		}
		if t >= 1.0 {
			this.m_fadeActive = false;
			if this.m_fadeLocking {
				this.ForceSettingsFOV();
			} else {
				this.ReleaseView(this.m_fadeAtTV);
			}
			return;
		}
		GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(this.m_fadeTick, 0.01, false);
	}

	private func StopFade(restore: Bool) -> Void {
		if !this.m_fadeActive {
			return;
		}
		this.m_fadeActive = false;
		if restore && this.m_owner.HoldsLock() {
			this.ForceSettingsFOV();
		}
	}

	// WIP: some scenes leave the FPP camera override at full weight until the next load.
	private func ResetSceneOverride() -> Void {
		if IsDefined(this.m_fppCam) && this.m_fppCam.GetCameraOverrideWeight() >= 0.999 && this.m_fppCam.ResetCameraOverride() {
			FTLog("[FovSentinel] " + GetLocalizedTextByKey(n"FovSentinel-Log-OverrideReset"));
		}
	}

	// WIP: mirror and TV scenes use internal FOV 30; other scenes may too.
	private func IsCloseUpViewFOV(fov: Float) -> Bool = fov > 0.0 && AbsF(fov - 30.0) < 0.5;

	private func UpdateMirrorState(state: ref<FovSentinelHudState>) -> Void {
		if !this.IsCloseUpViewFOV(state.internalFov) && !this.IsCloseUpViewFOV(state.suppressedInternalFov) {
			this.m_atMirror = false;
		} else if state.inScene && !state.inWorkspot {
			this.m_atMirror = true;
		}
	}

	private func IsInScene(player: ref<PlayerPuppet>) -> Bool = this.GetSceneTier(player) > 2;

	private func GetPlayerStateMachine(player: ref<PlayerPuppet>) -> ref<IBlackboard> {
		return GameInstance.GetBlackboardSystem(this.GetGameInstance()).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
	}

	private func GetSceneTier(player: ref<PlayerPuppet>) -> Int32 {
		let psm = this.GetPlayerStateMachine(player);
		return IsDefined(psm) ? psm.GetInt(GetAllBlackboardDefs().PlayerStateMachine.SceneTier) : 0;
	}

	private func IsInWorkspot(player: ref<PlayerPuppet>) -> Bool {
		let workspots = GameInstance.GetWorkspotSystem(this.GetGameInstance());
		return IsDefined(workspots) && workspots.IsActorInWorkspot(player);
	}

	private func IsAtScreen(player: ref<PlayerPuppet>) -> Bool {
		let psm = this.GetPlayerStateMachine(player);
		return IsDefined(psm) && psm.GetBool(GetAllBlackboardDefs().PlayerStateMachine.IsUIZoomDevice);
	}

	private func IsInCombat(player: ref<PlayerPuppet>) -> Bool {
		let psm = this.GetPlayerStateMachine(player);
		return IsDefined(psm) && psm.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Combat) == EnumInt(gamePSMCombat.InCombat);
	}

	private func IsInCover(player: ref<PlayerPuppet>) -> Bool {
		let psm = this.GetPlayerStateMachine(player);
		return IsDefined(psm) && psm.GetBool(GetAllBlackboardDefs().PlayerStateMachine.UsingCover);
	}

	private func GetWeaponKey(player: ref<PlayerPuppet>) -> CName {
		let weapon = GameObject.GetActiveWeapon(player);
		if !IsDefined(weapon) {
			return n"";
		}
		if weapon.IsMelee() {
			return n"FovSentinel-Text-Melee";
		}
		return weapon.IsRanged() ? n"FovSentinel-Text-Ranged" : n"";
	}

	private func GetCarryingKey(player: ref<PlayerPuppet>) -> CName {
		let psm = this.GetPlayerStateMachine(player);
		if !IsDefined(psm) {
			return n"";
		}
		let carrying: gamePSMBodyCarrying = IntEnum<gamePSMBodyCarrying>(psm.GetInt(GetAllBlackboardDefs().PlayerStateMachine.BodyCarrying));
		switch carrying {
			case gamePSMBodyCarrying.PickUp:
				return n"FovSentinel-Text-Carry-PickUp";
			case gamePSMBodyCarrying.Carry:
				return n"FovSentinel-Text-Carry-Carry";
			case gamePSMBodyCarrying.Dispose:
				return n"FovSentinel-Text-Carry-Dispose";
			case gamePSMBodyCarrying.Drop:
				return n"FovSentinel-Text-Carry-Drop";
			case gamePSMBodyCarrying.Aim:
				return n"FovSentinel-Text-Carry-Aim";
			case gamePSMBodyCarrying.Throw:
				return n"FovSentinel-Text-Carry-Throw";
			default:
				return n"";
		}
	}

	private func GetVehicleKey(vehicle: ref<VehicleObject>) -> CName {
		switch vehicle.GetVehicleType() {
			case gamedataVehicleType.Bike:
				return n"FovSentinel-Text-Vehicle-Bike";
			case gamedataVehicleType.Panzer:
				return n"FovSentinel-Text-Vehicle-Tank";
			default:
				return n"FovSentinel-Text-Vehicle-Car";
		}
	}

	private func GetHackingKey(player: ref<PlayerPuppet>) -> CName {
		let quickSlots = GameInstance.GetBlackboardSystem(this.GetGameInstance()).Get(GetAllBlackboardDefs().UI_QuickSlotsData);
		if IsDefined(quickSlots) && quickSlots.GetBool(GetAllBlackboardDefs().UI_QuickSlotsData.quickhackPanelOpen) {
			return n"FovSentinel-Text-Hacking-Quickhack";
		}
		let psm = this.GetPlayerStateMachine(player);
		if IsDefined(psm) && psm.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Vision) == EnumInt(gamePSMVision.Focus) {
			return n"FovSentinel-Text-Hacking-Scanner";
		}
		return n"";
	}

	private func GetBraindanceBoard() -> ref<IBlackboard> {
		return GameInstance.GetBlackboardSystem(this.GetGameInstance()).Get(GetAllBlackboardDefs().Braindance);
	}

	private func IsInBraindance() -> Bool {
		let braindance = this.GetBraindanceBoard();
		return IsDefined(braindance) && braindance.GetBool(GetAllBlackboardDefs().Braindance.IsActive);
	}

	private func IsBraindancePlayback() -> Bool {
		let braindance = this.GetBraindanceBoard();
		return this.IsInBraindance() && braindance.GetBool(GetAllBlackboardDefs().Braindance.IsFPP);
	}

	private func GetSituationKeys(state: ref<FovSentinelHudState>) -> array<CName> {
		let keys: array<CName>;
		if this.m_inPhotoMode {
			ArrayPush(keys, n"FovSentinel-Situation-PhotoMode");
		}
		if this.m_inMenu {
			ArrayPush(keys, n"FovSentinel-Situation-Menu");
		}
		if this.m_viewReleased || (this.m_fadeActive && !this.m_fadeLocking) {
			let atTV = this.m_viewReleased ? this.m_viewReleasedAtTV : this.m_fadeAtTV;
			ArrayPush(keys, atTV ? n"FovSentinel-Situation-TV" : n"FovSentinel-Situation-Mirror");
		} else if this.m_atMirror {
			ArrayPush(keys, n"FovSentinel-Situation-Mirror");
		}
		if state.atScreen {
			ArrayPush(keys, n"FovSentinel-Situation-Screen");
		}
		if state.inBraindance {
			ArrayPush(keys, state.braindancePlayback ? n"FovSentinel-Situation-BraindancePlayback" : n"FovSentinel-Situation-BraindanceEditing");
		}
		if state.inScene && !state.inBraindance {
			ArrayPush(keys, n"FovSentinel-Situation-Scene");
		}
		if state.asJohnny {
			ArrayPush(keys, n"FovSentinel-Situation-Johnny");
		}
		if IsNameValid(state.hacking) {
			ArrayPush(keys, n"FovSentinel-Situation-Hacking");
		}
		if IsNameValid(state.carrying) {
			ArrayPush(keys, n"FovSentinel-Situation-Carrying");
		}
		if state.inCover {
			ArrayPush(keys, n"FovSentinel-Situation-Cover");
		}
		if Equals(state.weapon, n"FovSentinel-Text-Melee") {
			ArrayPush(keys, n"FovSentinel-Situation-Melee");
		} else if Equals(state.weapon, n"FovSentinel-Text-Ranged") {
			ArrayPush(keys, n"FovSentinel-Situation-Ranged");
		}
		if state.inCombat {
			ArrayPush(keys, n"FovSentinel-Situation-Combat");
		}
		if state.inBraindance {
			return keys;
		}
		if IsNameValid(state.vehicle) {
			let tpp = this.IsTPP();
			if Equals(state.vehicle, n"FovSentinel-Text-Vehicle-Bike") {
				ArrayPush(keys, tpp ? n"FovSentinel-Situation-BikeTPP" : n"FovSentinel-Situation-BikeFPP");
			} else {
				ArrayPush(keys, tpp ? n"FovSentinel-Situation-CarTPP" : n"FovSentinel-Situation-CarFPP");
			}
		} else if state.inWorkspot {
			ArrayPush(keys, n"FovSentinel-Situation-Workspot");
		} else {
			ArrayPush(keys, n"FovSentinel-Situation-OnFoot");
		}
		return keys;
	}

	private func IsWidgetHidden(state: ref<FovSentinelHudState>) -> Bool {
		if !IsDefined(GetPlayer(this.GetGameInstance())) {
			return true;
		}

		let config = this.m_config;
		return this.HidesWidgetIn(config.hideInScenes, state, n"FovSentinel-Situation-Scene")
			|| this.HidesWidgetIn(config.hideInBraindancePlayback, state, n"FovSentinel-Situation-BraindancePlayback")
			|| this.HidesWidgetIn(config.hideInBraindanceEditing, state, n"FovSentinel-Situation-BraindanceEditing")
			|| this.HidesWidgetIn(config.hideAtMirrors, state, n"FovSentinel-Situation-Mirror")
			|| this.HidesWidgetIn(config.hideAtScreens, state, n"FovSentinel-Situation-Screen")
			|| this.HidesWidgetIn(config.hideOnFoot, state, n"FovSentinel-Situation-OnFoot")
			|| this.HidesWidgetIn(config.hideInCarFPP, state, n"FovSentinel-Situation-CarFPP")
			|| this.HidesWidgetIn(config.hideInCarTPP, state, n"FovSentinel-Situation-CarTPP")
			|| this.HidesWidgetIn(config.hideOnBikeFPP, state, n"FovSentinel-Situation-BikeFPP")
			|| this.HidesWidgetIn(config.hideOnBikeTPP, state, n"FovSentinel-Situation-BikeTPP")
			|| this.HidesWidgetIn(config.hideWhileHacking, state, n"FovSentinel-Situation-Hacking")
			|| this.HidesWidgetIn(config.hideInCombat, state, n"FovSentinel-Situation-Combat")
			|| this.HidesWidgetIn(config.hideInCover, state, n"FovSentinel-Situation-Cover")
			|| this.HidesWidgetIn(config.hideWithMelee, state, n"FovSentinel-Situation-Melee")
			|| this.HidesWidgetIn(config.hideWithRanged, state, n"FovSentinel-Situation-Ranged")
			|| this.HidesWidgetIn(config.hideWhileCarrying, state, n"FovSentinel-Situation-Carrying")
			|| this.HidesWidgetIn(config.hideAsJohnny, state, n"FovSentinel-Situation-Johnny");
	}

	private func HidesWidgetIn(enabled: Bool, state: ref<FovSentinelHudState>, key: CName) -> Bool = enabled && ArrayContains(state.situations, key);

	private func GetOwnersText() -> String {
		let text = "";
		for owner in FovControl.GetLockOwners() {
			text = StrLen(text) > 0 ? text + ", " + owner : owner;
		}
		return text;
	}

	private func UpdateHud() -> Void {
		if this.m_hudWaitTicks > 0 {
			this.m_hudWaitTicks -= 1;
			this.m_hud.SetVisible(false, false);
			return;
		}
		let state = new FovSentinelHudState();
		state.locked = this.IsLocked();
		state.foreign = state.locked && !this.m_owner.HoldsLock();
		state.displayFov = this.GetShownFOV(true);
		state.internalFov = this.GetShownFOV(false);
		state.requestedFov = this.GetRequestedFOV(true);
		state.requestedInternalFov = this.GetRequestedFOV(false);
		state.suppressedFov = this.GetSuppressedFOV(true);
		state.suppressedInternalFov = this.GetSuppressedFOV(false);
		state.vehicleSpeed = -1.0;
		let player = GetPlayer(this.GetGameInstance());
		if IsDefined(player) {
			state.sceneTier = this.GetSceneTier(player);
			state.inScene = this.IsInScene(player);
			state.inWorkspot = this.IsInWorkspot(player);
			state.atScreen = this.IsAtScreen(player);
			state.inCombat = this.IsInCombat(player);
			state.inCover = this.IsInCover(player);
			state.weapon = this.GetWeaponKey(player);
			state.carrying = this.GetCarryingKey(player);
			state.hacking = this.GetHackingKey(player);
			state.inBraindance = this.IsInBraindance();
			state.braindancePlayback = this.IsBraindancePlayback();
			state.asJohnny = player.IsJohnnyReplacer();
			let vehicle = player.GetMountedVehicle();
			if IsDefined(vehicle) {
				state.vehicle = this.GetVehicleKey(vehicle);
				state.vehicleSpeed = AbsF(vehicle.GetCurrentSpeed()) * 3.6;
			}
			this.UpdateMirrorState(state);
			state.situations = this.GetSituationKeys(state);
		}
		state.cameraOverride = this.m_enabled && IsDefined(this.m_fppCam) ? this.m_fppCam.GetCameraOverrideWeight() : -1.0;

		let blocked = state.requestedFov >= 0.0 && (this.m_lastRequested < 0.0 || AbsF(state.requestedFov - this.m_lastRequested) > 0.0005);
		this.m_lastRequested = state.requestedFov;

		let showWidget: Bool;
		switch this.m_config.widgetVisibility {
			case FovSentinelVisibility.OnlyWhenLocked:
				showWidget = state.locked;
				break;
			case FovSentinelVisibility.OnlyWhenUnlocked:
				showWidget = !state.locked;
				break;
			case FovSentinelVisibility.OnlyWhenIntercepted:
				showWidget = state.locked && state.ShowsRequested();
				break;
			default:
				showWidget = true;
		}
		showWidget = showWidget && this.m_config.widgetEnabled && !this.IsWidgetHidden(state);
		let showPanel = this.m_panelVisible;

		if !showWidget && !showPanel {
			this.m_hud.SetVisible(false, false);
			return;
		}

		if !this.m_hud.Attach(this.m_config) {
			return;
		}
		if this.m_hudFadeIn {
			this.m_hudFadeIn = false;
			this.m_hud.FadeIn();
		}

		if blocked && this.m_config.widgetFlash {
			this.m_hud.Flash();
		}
		if showPanel {
			state.owners = this.GetOwnersText();
		}

		this.m_hud.SetVisible(showWidget, showPanel);
		this.m_hud.Update(state);
	}

	private func LockedMessage() -> String {
		return StrReplace(GetLocalizedTextByKey(n"FovSentinel-Message-Locked"), "{fov}", IntToString(FovSentinelRound(this.GetShownFOV(true))));
	}

	private func Alert(msg: String, isLocked: Bool) -> Void {
		if this.m_config.alertsAllowed {
			this.ShowMessage(msg, isLocked ? SimpleMessageType.Relic : SimpleMessageType.Negative);
		}
	}

	private func Error(msg: String) -> Void {
		FTLog("[FovSentinel] [Error] " + msg);
		if this.m_config.errorsAllowed {
			this.ShowMessage(msg, SimpleMessageType.Negative);
		}
	}

	private func ShowMessage(msg: String, type: SimpleMessageType) -> Void {
		let blackboard = GameInstance.GetBlackboardSystem(this.GetGameInstance()).Get(GetAllBlackboardDefs().UI_Notifications);
		if !IsDefined(blackboard) {
			return;
		}

		let message: SimpleScreenMessage;
		message.isShown = true;
		message.duration = 5.0;
		message.message = msg;
		message.type = type;
		blackboard.SetVariant(GetAllBlackboardDefs().UI_Notifications.WarningMessage, ToVariant(message), true);
	}
}

@wrapMethod(HUDManager)
private final func PlayerAttachedCallback(playerPuppet: ref<GameObject>) -> Void {
	wrappedMethod(playerPuppet);

	let player = playerPuppet as PlayerPuppet;
	if !IsDefined(player) {
		return;
	}
	let system = FovSentinelSystem.Get(player.GetGame());
	if IsDefined(system) {
		system.OnPlayerAttached(player);
	}
}

@wrapMethod(HUDManager)
private final func PlayerDetachedCallback(playerPuppet: ref<GameObject>) -> Void {
	let player = playerPuppet as PlayerPuppet;
	if IsDefined(player) {
		let system = FovSentinelSystem.Get(player.GetGame());
		if IsDefined(system) {
			system.OnPlayerDetached(player);
		}
	}

	wrappedMethod(playerPuppet);
}

@wrapMethod(MinimapContainerController)
protected cb func OnPlayerAttach(playerGameObject: ref<GameObject>) -> Bool {
	let result = wrappedMethod(playerGameObject);
	let system = FovSentinelSystem.Get(playerGameObject.GetGame());
	if IsDefined(system) {
		system.OnMinimapAttached();
	}
	return result;
}
