enum FovSentinelPosition {
	TopLeft = 0,
	TopRight = 1,
	CenterLeft = 2,
	CenterRight = 3,
	BottomLeft = 4,
	BottomRight = 5
}

enum FovSentinelPadlockStyle {
	Chamfer = 0,
	ChamferFull = 1,
	ChamferSolid = 2,
	ChamferSolidClosed = 3,
	Round = 4,
	RoundThin = 5,
	RoundBold = 6,
	RoundSolid = 7,
	RoundBrackets = 8,
	RoundBracketsClosed = 9,
	RoundPill = 10,
	Square = 11,
	SquareSoft = 12
}

enum FovSentinelVisibility {
	Always = 0,
	OnlyWhenLocked = 1,
	OnlyWhenUnlocked = 2,
	OnlyWhenIntercepted = 3
}

enum FovSentinelColor {
	Cyan = 0,
	Yellow = 1,
	Orange = 2,
	Red = 3,
	Magenta = 4,
	Green = 5,
	White = 6,
	Gray = 7
}

enum FovSentinelSettingsFovHint {
	GraphicsSettings = 0
}

enum FovSentinelAutoLock {
	Off = 0,
	Always = 1,
	RestoreLast = 2
}

public class FovSentinelConfig {
	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Hotkeys")
	@runtimeProperty("ModSettings.category.order", "0")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-fovSentinelLockToggle")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-fovSentinelLockToggle-Description")
	public let fovSentinelLockToggle: EInputKey = EInputKey.IK_F1;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Hotkeys")
	@runtimeProperty("ModSettings.category.order", "0")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-fovSentinelLockOn")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-fovSentinelLockOn-Description")
	public let fovSentinelLockOn: EInputKey = EInputKey.IK_PageUp;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Hotkeys")
	@runtimeProperty("ModSettings.category.order", "0")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-fovSentinelLockOff")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-fovSentinelLockOff-Description")
	public let fovSentinelLockOff: EInputKey = EInputKey.IK_PageDown;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Hotkeys")
	@runtimeProperty("ModSettings.category.order", "0")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-fovSentinelPanelToggle")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-fovSentinelPanelToggle-Description")
	public let fovSentinelPanelToggle: EInputKey = EInputKey.IK_End;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-SettingsRange")
	@runtimeProperty("ModSettings.category.order", "1")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-settingsRangeEnabled")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-settingsRangeEnabled-Description")
	public let settingsRangeEnabled: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-SettingsRange")
	@runtimeProperty("ModSettings.category.order", "1")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-settingsRangeMin")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-settingsRangeMin-Description")
	@runtimeProperty("ModSettings.dependency", "settingsRangeEnabled")
	@runtimeProperty("ModSettings.step", "5")
	@runtimeProperty("ModSettings.min", "30")
	@runtimeProperty("ModSettings.max", "70")
	public let settingsRangeMin: Int32 = 70;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-SettingsRange")
	@runtimeProperty("ModSettings.category.order", "1")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-settingsRangeMax")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-settingsRangeMax-Description")
	@runtimeProperty("ModSettings.dependency", "settingsRangeEnabled")
	@runtimeProperty("ModSettings.step", "5")
	@runtimeProperty("ModSettings.min", "100")
	@runtimeProperty("ModSettings.max", "170")
	public let settingsRangeMax: Int32 = 100;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-SettingsRange")
	@runtimeProperty("ModSettings.category.order", "1")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-settingsFovHint")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-settingsFovHint-Description")
	@runtimeProperty("ModSettings.displayValues.GraphicsSettings", "FovSentinel-Value-SettingsFovHint-GraphicsSettings")
	public let settingsFovHint: FovSentinelSettingsFovHint = FovSentinelSettingsFovHint.GraphicsSettings;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Widget")
	@runtimeProperty("ModSettings.category.order", "2")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-widgetEnabled")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-widgetEnabled-Description")
	public let widgetEnabled: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Widget")
	@runtimeProperty("ModSettings.category.order", "2")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-widgetVisibility")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-widgetVisibility-Description")
	@runtimeProperty("ModSettings.dependency", "widgetEnabled")
	@runtimeProperty("ModSettings.displayValues.Always", "FovSentinel-Value-Visibility-Always")
	@runtimeProperty("ModSettings.displayValues.OnlyWhenLocked", "FovSentinel-Value-Visibility-OnlyWhenLocked")
	@runtimeProperty("ModSettings.displayValues.OnlyWhenUnlocked", "FovSentinel-Value-Visibility-OnlyWhenUnlocked")
	@runtimeProperty("ModSettings.displayValues.OnlyWhenIntercepted", "FovSentinel-Value-Visibility-OnlyWhenIntercepted")
	public let widgetVisibility: FovSentinelVisibility = FovSentinelVisibility.Always;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Widget")
	@runtimeProperty("ModSettings.category.order", "2")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-fovSentinelPadlockStyle")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-fovSentinelPadlockStyle-Description")
	@runtimeProperty("ModSettings.dependency", "widgetEnabled")
	@runtimeProperty("ModSettings.displayValues.Chamfer", "FovSentinel-Value-Style-Chamfer")
	@runtimeProperty("ModSettings.displayValues.ChamferFull", "FovSentinel-Value-Style-ChamferFull")
	@runtimeProperty("ModSettings.displayValues.ChamferSolid", "FovSentinel-Value-Style-ChamferSolid")
	@runtimeProperty("ModSettings.displayValues.ChamferSolidClosed", "FovSentinel-Value-Style-ChamferSolidClosed")
	@runtimeProperty("ModSettings.displayValues.Round", "FovSentinel-Value-Style-Round")
	@runtimeProperty("ModSettings.displayValues.RoundThin", "FovSentinel-Value-Style-RoundThin")
	@runtimeProperty("ModSettings.displayValues.RoundBold", "FovSentinel-Value-Style-RoundBold")
	@runtimeProperty("ModSettings.displayValues.RoundSolid", "FovSentinel-Value-Style-RoundSolid")
	@runtimeProperty("ModSettings.displayValues.RoundBrackets", "FovSentinel-Value-Style-RoundBrackets")
	@runtimeProperty("ModSettings.displayValues.RoundBracketsClosed", "FovSentinel-Value-Style-RoundBracketsClosed")
	@runtimeProperty("ModSettings.displayValues.RoundPill", "FovSentinel-Value-Style-RoundPill")
	@runtimeProperty("ModSettings.displayValues.Square", "FovSentinel-Value-Style-Square")
	@runtimeProperty("ModSettings.displayValues.SquareSoft", "FovSentinel-Value-Style-SquareSoft")
	public let fovSentinelPadlockStyle: FovSentinelPadlockStyle = FovSentinelPadlockStyle.ChamferSolidClosed;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Widget")
	@runtimeProperty("ModSettings.category.order", "2")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-widgetPosition")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-widgetPosition-Description")
	@runtimeProperty("ModSettings.dependency", "widgetEnabled")
	@runtimeProperty("ModSettings.displayValues.TopLeft", "FovSentinel-Value-Position-TopLeft")
	@runtimeProperty("ModSettings.displayValues.TopRight", "FovSentinel-Value-Position-TopRight")
	@runtimeProperty("ModSettings.displayValues.CenterLeft", "FovSentinel-Value-Position-CenterLeft")
	@runtimeProperty("ModSettings.displayValues.CenterRight", "FovSentinel-Value-Position-CenterRight")
	@runtimeProperty("ModSettings.displayValues.BottomLeft", "FovSentinel-Value-Position-BottomLeft")
	@runtimeProperty("ModSettings.displayValues.BottomRight", "FovSentinel-Value-Position-BottomRight")
	public let widgetPosition: FovSentinelPosition = FovSentinelPosition.TopRight;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Widget")
	@runtimeProperty("ModSettings.category.order", "2")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-widgetMarginX")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-widgetMarginX-Description")
	@runtimeProperty("ModSettings.dependency", "widgetEnabled")
	@runtimeProperty("ModSettings.step", "4")
	@runtimeProperty("ModSettings.min", "0")
	@runtimeProperty("ModSettings.max", "1600")
	public let widgetMarginX: Int32 = 76;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Widget")
	@runtimeProperty("ModSettings.category.order", "2")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-widgetMarginY")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-widgetMarginY-Description")
	@runtimeProperty("ModSettings.dependency", "widgetEnabled")
	@runtimeProperty("ModSettings.step", "4")
	@runtimeProperty("ModSettings.min", "0")
	@runtimeProperty("ModSettings.max", "1000")
	public let widgetMarginY: Int32 = 180;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Widget")
	@runtimeProperty("ModSettings.category.order", "2")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-widgetSizeOffset")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-widgetSizeOffset-Description")
	@runtimeProperty("ModSettings.dependency", "widgetEnabled")
	@runtimeProperty("ModSettings.step", "1")
	@runtimeProperty("ModSettings.min", "-50")
	@runtimeProperty("ModSettings.max", "100")
	public let widgetSizeOffset: Int32 = 0;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Widget")
	@runtimeProperty("ModSettings.category.order", "2")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-widgetOpacity")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-widgetOpacity-Description")
	@runtimeProperty("ModSettings.dependency", "widgetEnabled")
	@runtimeProperty("ModSettings.step", "1")
	@runtimeProperty("ModSettings.min", "10")
	@runtimeProperty("ModSettings.max", "100")
	public let widgetOpacity: Int32 = 40;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Widget")
	@runtimeProperty("ModSettings.category.order", "2")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-widgetFlash")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-widgetFlash-Description")
	@runtimeProperty("ModSettings.dependency", "widgetEnabled")
	public let widgetFlash: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Colors")
	@runtimeProperty("ModSettings.category.order", "3")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-colorLocked")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-colorLocked-Description")
	@runtimeProperty("ModSettings.displayValues.Cyan", "FovSentinel-Value-Color-Cyan")
	@runtimeProperty("ModSettings.displayValues.Yellow", "FovSentinel-Value-Color-Yellow")
	@runtimeProperty("ModSettings.displayValues.Orange", "FovSentinel-Value-Color-Orange")
	@runtimeProperty("ModSettings.displayValues.Red", "FovSentinel-Value-Color-Red")
	@runtimeProperty("ModSettings.displayValues.Magenta", "FovSentinel-Value-Color-Magenta")
	@runtimeProperty("ModSettings.displayValues.Green", "FovSentinel-Value-Color-Green")
	@runtimeProperty("ModSettings.displayValues.White", "FovSentinel-Value-Color-White")
	@runtimeProperty("ModSettings.displayValues.Gray", "FovSentinel-Value-Color-Gray")
	public let colorLocked: FovSentinelColor = FovSentinelColor.Cyan;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Colors")
	@runtimeProperty("ModSettings.category.order", "3")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-colorUnlocked")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-colorUnlocked-Description")
	@runtimeProperty("ModSettings.displayValues.Cyan", "FovSentinel-Value-Color-Cyan")
	@runtimeProperty("ModSettings.displayValues.Yellow", "FovSentinel-Value-Color-Yellow")
	@runtimeProperty("ModSettings.displayValues.Orange", "FovSentinel-Value-Color-Orange")
	@runtimeProperty("ModSettings.displayValues.Red", "FovSentinel-Value-Color-Red")
	@runtimeProperty("ModSettings.displayValues.Magenta", "FovSentinel-Value-Color-Magenta")
	@runtimeProperty("ModSettings.displayValues.Green", "FovSentinel-Value-Color-Green")
	@runtimeProperty("ModSettings.displayValues.White", "FovSentinel-Value-Color-White")
	@runtimeProperty("ModSettings.displayValues.Gray", "FovSentinel-Value-Color-Gray")
	public let colorUnlocked: FovSentinelColor = FovSentinelColor.Red;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Colors")
	@runtimeProperty("ModSettings.category.order", "3")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-colorForeign")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-colorForeign-Description")
	@runtimeProperty("ModSettings.displayValues.Cyan", "FovSentinel-Value-Color-Cyan")
	@runtimeProperty("ModSettings.displayValues.Yellow", "FovSentinel-Value-Color-Yellow")
	@runtimeProperty("ModSettings.displayValues.Orange", "FovSentinel-Value-Color-Orange")
	@runtimeProperty("ModSettings.displayValues.Red", "FovSentinel-Value-Color-Red")
	@runtimeProperty("ModSettings.displayValues.Magenta", "FovSentinel-Value-Color-Magenta")
	@runtimeProperty("ModSettings.displayValues.Green", "FovSentinel-Value-Color-Green")
	@runtimeProperty("ModSettings.displayValues.White", "FovSentinel-Value-Color-White")
	@runtimeProperty("ModSettings.displayValues.Gray", "FovSentinel-Value-Color-Gray")
	public let colorForeign: FovSentinelColor = FovSentinelColor.Orange;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Colors")
	@runtimeProperty("ModSettings.category.order", "3")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-colorRequested")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-colorRequested-Description")
	@runtimeProperty("ModSettings.displayValues.Cyan", "FovSentinel-Value-Color-Cyan")
	@runtimeProperty("ModSettings.displayValues.Yellow", "FovSentinel-Value-Color-Yellow")
	@runtimeProperty("ModSettings.displayValues.Orange", "FovSentinel-Value-Color-Orange")
	@runtimeProperty("ModSettings.displayValues.Red", "FovSentinel-Value-Color-Red")
	@runtimeProperty("ModSettings.displayValues.Magenta", "FovSentinel-Value-Color-Magenta")
	@runtimeProperty("ModSettings.displayValues.Green", "FovSentinel-Value-Color-Green")
	@runtimeProperty("ModSettings.displayValues.White", "FovSentinel-Value-Color-White")
	@runtimeProperty("ModSettings.displayValues.Gray", "FovSentinel-Value-Color-Gray")
	public let colorRequested: FovSentinelColor = FovSentinelColor.Yellow;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-InfoPanel")
	@runtimeProperty("ModSettings.category.order", "4")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-panelEnabled")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-panelEnabled-Description")
	public let panelEnabled: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-InfoPanel")
	@runtimeProperty("ModSettings.category.order", "4")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-panelShowInternal")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-panelShowInternal-Description")
	public let panelShowInternal: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-InfoPanel")
	@runtimeProperty("ModSettings.category.order", "4")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-panelPosition")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-panelPosition-Description")
	@runtimeProperty("ModSettings.displayValues.TopLeft", "FovSentinel-Value-Position-TopLeft")
	@runtimeProperty("ModSettings.displayValues.TopRight", "FovSentinel-Value-Position-TopRight")
	@runtimeProperty("ModSettings.displayValues.CenterLeft", "FovSentinel-Value-Position-CenterLeft")
	@runtimeProperty("ModSettings.displayValues.CenterRight", "FovSentinel-Value-Position-CenterRight")
	@runtimeProperty("ModSettings.displayValues.BottomLeft", "FovSentinel-Value-Position-BottomLeft")
	@runtimeProperty("ModSettings.displayValues.BottomRight", "FovSentinel-Value-Position-BottomRight")
	public let panelPosition: FovSentinelPosition = FovSentinelPosition.CenterLeft;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-InfoPanel")
	@runtimeProperty("ModSettings.category.order", "4")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-panelMarginX")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-panelMarginX-Description")
	@runtimeProperty("ModSettings.step", "4")
	@runtimeProperty("ModSettings.min", "0")
	@runtimeProperty("ModSettings.max", "1600")
	public let panelMarginX: Int32 = 24;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-InfoPanel")
	@runtimeProperty("ModSettings.category.order", "4")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-panelMarginY")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-panelMarginY-Description")
	@runtimeProperty("ModSettings.step", "4")
	@runtimeProperty("ModSettings.min", "0")
	@runtimeProperty("ModSettings.max", "1000")
	public let panelMarginY: Int32 = 0;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-InfoPanel")
	@runtimeProperty("ModSettings.category.order", "4")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-panelSizeOffset")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-panelSizeOffset-Description")
	@runtimeProperty("ModSettings.step", "1")
	@runtimeProperty("ModSettings.min", "-90")
	@runtimeProperty("ModSettings.max", "50")
	public let panelSizeOffset: Int32 = 0;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-InfoPanel")
	@runtimeProperty("ModSettings.category.order", "4")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-panelOpacity")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-panelOpacity-Description")
	@runtimeProperty("ModSettings.step", "1")
	@runtimeProperty("ModSettings.min", "10")
	@runtimeProperty("ModSettings.max", "100")
	public let panelOpacity: Int32 = 100;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideInScenes")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideInScenes-Description")
	public let hideInScenes: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideInBraindancePlayback")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideInBraindancePlayback-Description")
	public let hideInBraindancePlayback: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideInBraindanceEditing")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideInBraindanceEditing-Description")
	public let hideInBraindanceEditing: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideAtMirrors")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideAtMirrors-Description")
	public let hideAtMirrors: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideAtScreens")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideAtScreens-Description")
	public let hideAtScreens: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideOnFoot")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideOnFoot-Description")
	public let hideOnFoot: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideInCover")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideInCover-Description")
	public let hideInCover: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideWhileCarrying")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideWhileCarrying-Description")
	public let hideWhileCarrying: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideWithMelee")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideWithMelee-Description")
	public let hideWithMelee: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideWithRanged")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideWithRanged-Description")
	public let hideWithRanged: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideInCombat")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideInCombat-Description")
	public let hideInCombat: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideWhileHacking")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideWhileHacking-Description")
	public let hideWhileHacking: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideInCarFPP")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideInCarFPP-Description")
	public let hideInCarFPP: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideInCarTPP")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideInCarTPP-Description")
	public let hideInCarTPP: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideOnBikeFPP")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideOnBikeFPP-Description")
	public let hideOnBikeFPP: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideOnBikeTPP")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideOnBikeTPP-Description")
	public let hideOnBikeTPP: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-HideWidget")
	@runtimeProperty("ModSettings.category.order", "5")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-hideAsJohnny")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-hideAsJohnny-Description")
	public let hideAsJohnny: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-exclusiveLockControl")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-exclusiveLockControl-Description")
	public let exclusiveLockControl: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockInScenes")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockInScenes-Description")
	public let autoLockInScenes: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-resetSceneOverride")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-resetSceneOverride-Description")
	public let resetSceneOverride: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockInBraindancePlayback")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockInBraindancePlayback-Description")
	public let autoLockInBraindancePlayback: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockInBraindanceEditing")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockInBraindanceEditing-Description")
	public let autoLockInBraindanceEditing: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoUnlockAtMirrors")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoUnlockAtMirrors-Description")
	public let autoUnlockAtMirrors: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoUnlockAtTV")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoUnlockAtTV-Description")
	public let autoUnlockAtTV: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-smoothViewTransitions")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-smoothViewTransitions-Description")
	public let smoothViewTransitions: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockOnFoot")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockOnFoot-Description")
	public let autoLockOnFoot: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoSetFovOnFoot")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoSetFovOnFoot-Description")
	public let autoSetFovOnFoot: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockInCover")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockInCover-Description")
	public let autoLockInCover: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockWhileCarrying")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockWhileCarrying-Description")
	public let autoLockWhileCarrying: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockWithMelee")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockWithMelee-Description")
	public let autoLockWithMelee: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockWithRanged")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockWithRanged-Description")
	public let autoLockWithRanged: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockInCombat")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockInCombat-Description")
	public let autoLockInCombat: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockWhileHacking")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockWhileHacking-Description")
	public let autoLockWhileHacking: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockInCarFPP")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockInCarFPP-Description")
	public let autoLockInCarFPP: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockInCarTPP")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockInCarTPP-Description")
	public let autoLockInCarTPP: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockOnBikeFPP")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockOnBikeFPP-Description")
	public let autoLockOnBikeFPP: Bool = true;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockOnBikeTPP")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockOnBikeTPP-Description")
	public let autoLockOnBikeTPP: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLockAsJohnny")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLockAsJohnny-Description")
	public let autoLockAsJohnny: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Automation")
	@runtimeProperty("ModSettings.category.order", "6")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-autoLock")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-autoLock-Description")
	@runtimeProperty("ModSettings.displayValues.Off", "FovSentinel-Value-AutoLock-Off")
	@runtimeProperty("ModSettings.displayValues.Always", "FovSentinel-Value-AutoLock-Always")
	@runtimeProperty("ModSettings.displayValues.RestoreLast", "FovSentinel-Value-AutoLock-RestoreLast")
	public let autoLock: FovSentinelAutoLock = FovSentinelAutoLock.Off;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Notifications")
	@runtimeProperty("ModSettings.category.order", "7")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-alertsAllowed")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-alertsAllowed-Description")
	public let alertsAllowed: Bool = false;

	@runtimeProperty("ModSettings.mod", "FovSentinel-Mod")
	@runtimeProperty("ModSettings.category", "FovSentinel-Category-Notifications")
	@runtimeProperty("ModSettings.category.order", "7")
	@runtimeProperty("ModSettings.displayName", "FovSentinel-Setting-errorsAllowed")
	@runtimeProperty("ModSettings.description", "FovSentinel-Setting-errorsAllowed-Description")
	public let errorsAllowed: Bool = true;
}
