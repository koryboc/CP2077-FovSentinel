import Codeware.UI.ScreenHelper

public class FovSentinelHudState {
	public let locked: Bool;
	public let foreign: Bool;
	public let owners: String;
	public let situations: array<CName>;
	public let displayFov: Float;
	public let internalFov: Float;
	public let requestedFov: Float;
	public let requestedInternalFov: Float;
	public let suppressedFov: Float;
	public let suppressedInternalFov: Float;
	public let inScene: Bool;
	public let sceneTier: Int32;
	public let inWorkspot: Bool;
	public let atScreen: Bool;
	public let cameraOverride: Float;
	public let inCombat: Bool;
	public let inCover: Bool;
	public let weapon: CName;
	public let carrying: CName;
	public let vehicle: CName;
	public let vehicleSpeed: Float;
	public let hacking: CName;
	public let inBraindance: Bool;
	public let asJohnny: Bool;

	public func HasFov() -> Bool = this.internalFov > 0.0;

	public func ShowsRequested() -> Bool = this.BlockedFov() >= 0.0;

	public func BlockedFov() -> Float {
		if !this.HasFov() {
			return -1.0;
		}
		let shown = FovSentinelRound(this.displayFov);
		let fov = -1.0;
		if this.requestedFov >= 0.0 && FovSentinelRound(this.requestedFov) != shown {
			fov = this.requestedFov;
		}
		if this.suppressedFov >= 0.0 && FovSentinelRound(this.suppressedFov) != shown && (fov < 0.0 || this.suppressedFov < fov) {
			fov = this.suppressedFov;
		}
		return fov;
	}
}

// WIP: layout is scaled from 3840x2160 and only matches the vanilla HUD on 16:9.
public class FovSentinelHud {
	private let m_window: wref<inkCompoundWidget>;
	private let m_config: ref<FovSentinelConfig>;
	private let m_widget: ref<inkVerticalPanel>;
	private let m_padlock: ref<inkImage>;
	private let m_padlockSize: Int32;
	private let m_style: FovSentinelPadlockStyle;
	private let m_widgetFov: ref<inkText>;
	private let m_widgetRequested: ref<inkText>;
	private let m_padlockState: Int32;
	private let m_padlockColor: Int32;
	private let m_flashTicks: Int32;
	private let m_panel: ref<inkCanvas>;
	private let m_panelContent: ref<inkHorizontalPanel>;
	private let m_panelBackground: ref<inkRectangle>;
	private let m_labels: array<ref<inkText>>;
	private let m_values: array<ref<inkText>>;
	private let m_widgetScale: Float;
	private let m_panelScale: Float;
	private let m_screenScale: Float;
	private let m_resolution: String;

	public func Attach(config: ref<FovSentinelConfig>) -> Bool {
		let layer = GameInstance.GetInkSystem().GetLayer(n"inkHUDLayer");
		if !IsDefined(layer) {
			return false;
		}
		let window = layer.GetVirtualWindow();
		if !IsDefined(window) {
			return false;
		}

		let resolution = ScreenHelper.GetResolution(GetGameInstance());
		if IsDefined(this.m_window) && IsDefined(this.m_widget) && Equals(resolution, this.m_resolution) {
			return true;
		}
		this.Detach();

		this.m_config = config;
		this.m_resolution = resolution;
		this.m_screenScale = FovSentinelScreenScale();
		let widgetScale = this.m_screenScale * MaxF(0.05, 0.56 * (1.0 + Cast<Float>(config.widgetSizeOffset) / 100.0));
		this.m_padlockSize = FovSentinelPadlockSize(118.0 * widgetScale);
		this.m_widgetScale = Cast<Float>(this.m_padlockSize) / 118.0;
		this.m_panelScale = this.m_screenScale * MaxF(0.1, 1.0 + Cast<Float>(config.panelSizeOffset) / 100.0);
		this.m_padlockState = -1;
		this.m_padlockColor = -1;
		this.BuildWidget();
		this.BuildPanel();
		this.m_widget.Reparent(window);
		this.m_panel.Reparent(window);
		this.m_window = window;
		return true;
	}

	public func Detach() -> Void {
		if IsDefined(this.m_window) {
			if IsDefined(this.m_widget) {
				this.m_window.RemoveChild(this.m_widget);
			}
			if IsDefined(this.m_panel) {
				this.m_window.RemoveChild(this.m_panel);
			}
		}
		this.m_window = null;
		this.m_widget = null;
		this.m_panel = null;
		ArrayClear(this.m_labels);
		ArrayClear(this.m_values);
	}

	public func FadeIn() -> Void {
		this.PlayFadeIn(this.m_widget, Cast<Float>(this.m_config.widgetOpacity) / 100.0);
		this.PlayFadeIn(this.m_panel, Cast<Float>(this.m_config.panelOpacity) / 100.0);
	}

	public func SetVisible(widget: Bool, panel: Bool) -> Void {
		if IsDefined(this.m_widget) {
			this.m_widget.SetVisible(widget);
		}
		if IsDefined(this.m_panel) {
			this.m_panel.SetVisible(panel);
		}
	}

	public func Flash() -> Void {
		this.m_flashTicks = 6;
	}

	public func Update(state: ref<FovSentinelHudState>) -> Void {
		if this.m_widget.IsVisible() {
			this.UpdateWidget(state);
		} else {
			this.m_flashTicks = 0;
		}

		if this.m_panel.IsVisible() {
			this.UpdatePanel(state);
		}
	}

	private func UpdateWidget(state: ref<FovSentinelHudState>) -> Void {
		this.SetPadlock(state.locked);

		let color = state.locked ? (state.foreign ? this.m_config.colorForeign : this.m_config.colorLocked) : this.m_config.colorUnlocked;
		let flashing = this.m_flashTicks > 0 && this.m_flashTicks % 2 == 0;
		if this.m_flashTicks > 0 {
			this.m_flashTicks -= 1;
		}
		this.SetPadlockColor(flashing ? this.m_config.colorRequested : color);

		this.SetText(this.m_widgetFov, state.HasFov() ? IntToString(FovSentinelRound(state.displayFov)) : GetLocalizedTextByKey(n"FovSentinel-Text-NoFov"));
		let blocked = state.BlockedFov();
		this.m_widgetRequested.SetVisible(blocked >= 0.0);
		if blocked >= 0.0 {
			this.SetText(this.m_widgetRequested, IntToString(FovSentinelRound(blocked)));
		}
	}

	private func UpdatePanel(state: ref<FovSentinelHudState>) -> Void {
		let hasFov = state.HasFov();
		this.SetText(this.m_values[0], state.locked ? (state.foreign ? GetLocalizedTextByKey(n"FovSentinel-Text-OnForeign") : GetLocalizedTextByKey(n"FovSentinel-Text-On")) : GetLocalizedTextByKey(n"FovSentinel-Text-Off"));
		this.SetRow(1, state.locked, StrLen(state.owners) > 0 ? state.owners : GetLocalizedTextByKey(n"FovSentinel-Text-None"));
		this.SetRow(2, true, this.ListText(state.situations));
		this.SetRow(3, hasFov, FloatToStringPrec(state.displayFov, 3));
		let internal = this.m_config.panelShowInternal;
		this.SetRow(4, hasFov && internal, FloatToStringPrec(state.internalFov, 3));
		let showSuppressed = hasFov && state.suppressedInternalFov >= 0.0 && AbsF(state.suppressedInternalFov - state.internalFov) >= 0.0005;
		let showRequested = hasFov && state.requestedInternalFov >= 0.0 && AbsF(state.requestedInternalFov - state.internalFov) >= 0.0005
			&& !(showSuppressed && AbsF(state.requestedInternalFov - state.suppressedInternalFov) < 0.0005);
		this.SetRow(5, showRequested, FloatToStringPrec(state.requestedFov, 3));
		this.SetRow(6, showRequested && internal, FloatToStringPrec(state.requestedInternalFov, 3));
		this.SetRow(7, showSuppressed, FloatToStringPrec(state.suppressedFov, 3));
		this.SetRow(8, showSuppressed && internal, FloatToStringPrec(state.suppressedInternalFov, 3));
		this.SetRow(9, true, this.YesNo(state.inScene));
		this.SetRow(10, true, IntToString(state.sceneTier));
		this.SetRow(11, true, this.YesNo(state.inWorkspot));
		this.SetRow(12, true, this.YesNo(state.atScreen));
		this.SetRow(13, state.cameraOverride >= 0.0, FloatToStringPrec(state.cameraOverride, 3));
		this.SetRow(14, true, this.YesNo(state.inCombat));
		this.SetRow(15, true, this.YesNo(state.inCover));
		this.SetRow(16, true, this.KeyText(state.weapon));
		this.SetRow(17, true, this.KeyText(state.carrying));
		this.SetRow(18, true, this.KeyText(state.vehicle));
		this.SetRow(19, state.vehicleSpeed >= 0.0, FloatToStringPrec(state.vehicleSpeed, 1));
		this.SetRow(20, true, this.KeyText(state.hacking));
		this.SetRow(21, true, this.YesNo(state.inBraindance));
		this.SetRow(22, true, this.YesNo(state.asJohnny));
		this.ResizePanel();
	}

	private func ResizePanel() -> Void {
		let size = this.m_panelContent.GetDesiredSize();
		let current = this.m_panelBackground.GetSize();
		if AbsF(current.X - size.X) >= 0.5 || AbsF(current.Y - size.Y) >= 0.5 {
			this.m_panelBackground.SetSize(size);
		}
	}

	private func SetPadlock(locked: Bool) -> Void {
		let state = locked ? 1 : 0;
		if this.m_padlockState == state {
			return;
		}
		this.m_padlockState = state;
		this.m_padlock.SetTexturePart(FovSentinelPadlockPart(locked, this.m_padlockSize));
	}

	private func SetPadlockColor(color: FovSentinelColor) -> Void {
		let solid = FovSentinelPadlockSolid(this.m_style, this.m_padlockState == 1);
		let key = EnumInt(color) * 2 + (solid ? 1 : 0);
		if this.m_padlockColor == key {
			return;
		}
		this.m_padlockColor = key;

		let hdr = FovSentinelColorValue(color);
		this.m_padlock.SetTintColor(hdr);
		this.m_widgetFov.SetTintColor(solid ? HDRColor(0.0, 0.0, 0.0, 1.0) : hdr);
	}

	private func KeyText(key: CName) -> String = IsNameValid(key) ? GetLocalizedTextByKey(key) : GetLocalizedTextByKey(n"FovSentinel-Text-None");

	private func ListText(keys: array<CName>) -> String {
		let text = "";
		for key in keys {
			text = StrLen(text) > 0 ? text + ", " + GetLocalizedTextByKey(key) : GetLocalizedTextByKey(key);
		}
		return StrLen(text) > 0 ? text : GetLocalizedTextByKey(n"FovSentinel-Text-None");
	}

	private func YesNo(value: Bool) -> String = GetLocalizedTextByKey(value ? n"FovSentinel-Text-Yes" : n"FovSentinel-Text-No");

	private func SetRow(index: Int32, visible: Bool, value: String) -> Void {
		this.m_labels[index].SetVisible(visible);
		this.m_values[index].SetVisible(visible);
		if visible {
			this.SetText(this.m_values[index], value);
		}
	}

	private func SetText(widget: ref<inkText>, text: String) -> Void {
		if IsDefined(widget) && NotEquals(widget.GetText(), text) {
			widget.SetText(text);
		}
	}

	private func BuildWidget() -> Void {
		let config = this.m_config;
		let color = FovSentinelColorValue(config.colorUnlocked);
		this.m_style = config.fovSentinelPadlockStyle;

		let root = new inkVerticalPanel();
		root.SetName(n"FovSentinelWidget");
		this.ApplyPosition(root, config.widgetPosition, config.widgetMarginX, config.widgetMarginY);
		root.SetFitToContent(true);
		root.SetOpacity(Cast<Float>(config.widgetOpacity) / 100.0);

		let padlock = FovSentinelNewPadlock(config.fovSentinelPadlockStyle, false, this.m_padlockSize, color);
		padlock.SetName(n"padlock");
		padlock.SetHAlign(inkEHorizontalAlign.Center);
		padlock.Reparent(root);
		this.m_padlock = padlock.GetWidgetByIndex(0) as inkImage;

		let body = new inkCanvas();
		body.SetName(n"body");
		body.SetAnchor(inkEAnchor.TopLeft);
		body.SetMargin(inkMargin(this.Scaled(6.0), this.Scaled(60.0), 0.0, 0.0));
		body.SetSize(Vector2(this.Scaled(76.0), this.Scaled(52.0)));
		body.Reparent(padlock);

		let fov = this.NewText(n"fov", 38, this.m_widgetScale, color, body);
		fov.SetAnchor(inkEAnchor.Centered);
		fov.SetAnchorPoint(Vector2(0.5, 0.5));

		let requested = this.NewText(n"requested", 34, this.m_widgetScale, FovSentinelColorValue(config.colorRequested), root);
		requested.SetHAlign(inkEHorizontalAlign.Center);
		requested.SetMargin(inkMargin(0.0, this.Scaled(4.0), 0.0, 0.0));
		requested.SetAffectsLayoutWhenHidden(false);
		requested.SetVisible(false);

		this.m_widget = root;
		this.m_widgetFov = fov;
		this.m_widgetRequested = requested;
	}

	private func BuildPanel() -> Void {
		let config = this.m_config;
		let labelColor = HDRColor(0.85, 0.85, 0.85, 1.0);
		let valueColor = FovSentinelColorValue(FovSentinelColor.Cyan);
		let padding = this.PanelScaled(16.0);

		let root = new inkCanvas();
		root.SetName(n"FovSentinelPanel");
		root.SetAnchor(inkEAnchor.Fill);
		root.SetOpacity(Cast<Float>(config.panelOpacity) / 100.0);
		root.SetVisible(false);

		let background = new inkRectangle();
		background.SetName(n"background");
		this.ApplyPosition(background, config.panelPosition, config.panelMarginX, config.panelMarginY);
		background.SetSize(Vector2(this.PanelScaled(520.0), this.PanelScaled(208.0)));
		background.SetTintColor(HDRColor(0.0, 0.0, 0.0, 1.0));
		background.SetOpacity(0.38);
		background.Reparent(root);

		let content = new inkHorizontalPanel();
		content.SetName(n"content");
		this.ApplyPosition(content, config.panelPosition, config.panelMarginX, config.panelMarginY);
		content.SetFitToContent(true);
		content.Reparent(root);

		let columns = new inkHorizontalPanel();
		columns.SetName(n"columns");
		columns.SetMargin(inkMargin(padding, padding, padding, padding));
		columns.SetFitToContent(true);
		columns.Reparent(content);

		let labels = new inkVerticalPanel();
		labels.SetName(n"labels");
		labels.SetFitToContent(true);
		labels.Reparent(columns);

		let values = new inkVerticalPanel();
		values.SetName(n"values");
		values.SetMargin(inkMargin(this.PanelScaled(32.0), 0.0, 0.0, 0.0));
		values.SetFitToContent(true);
		values.Reparent(columns);

		let names: array<String> = [
			GetLocalizedTextByKey(n"FovSentinel-Label-LockState"),
			GetLocalizedTextByKey(n"FovSentinel-Label-LockOwners"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Situation"),
			GetLocalizedTextByKey(n"FovSentinel-Label-DisplayFov"),
			GetLocalizedTextByKey(n"FovSentinel-Label-InternalFov"),
			GetLocalizedTextByKey(n"FovSentinel-Label-RequestedDisplayFov"),
			GetLocalizedTextByKey(n"FovSentinel-Label-RequestedInternalFov"),
			GetLocalizedTextByKey(n"FovSentinel-Label-SuppressedDisplayFov"),
			GetLocalizedTextByKey(n"FovSentinel-Label-SuppressedInternalFov"),
			GetLocalizedTextByKey(n"FovSentinel-Label-InScene"),
			GetLocalizedTextByKey(n"FovSentinel-Label-SceneTier"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Workspot"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Screen"),
			GetLocalizedTextByKey(n"FovSentinel-Label-CameraOverride"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Combat"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Cover"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Weapon"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Carrying"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Vehicle"),
			GetLocalizedTextByKey(n"FovSentinel-Label-VehicleSpeed"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Hacking"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Braindance"),
			GetLocalizedTextByKey(n"FovSentinel-Label-Johnny")
		];
		for name in names {
			let label = this.NewText(n"label", 30, this.m_panelScale, labelColor, labels);
			label.SetText(name);
			label.SetAffectsLayoutWhenHidden(false);
			ArrayPush(this.m_labels, label);

			let value = this.NewText(n"value", 30, this.m_panelScale, valueColor, values);
			value.SetAffectsLayoutWhenHidden(false);
			ArrayPush(this.m_values, value);
		}

		this.m_panel = root;
		this.m_panelContent = content;
		this.m_panelBackground = background;
	}

	private func ApplyPosition(widget: ref<inkWidget>, position: FovSentinelPosition, marginX: Int32, marginY: Int32) -> Void {
		let x = Cast<Float>(FovSentinelRound(Cast<Float>(marginX) * this.m_screenScale));
		let y = Cast<Float>(FovSentinelRound(Cast<Float>(marginY) * this.m_screenScale));
		switch position {
			case FovSentinelPosition.TopLeft:
				widget.SetAnchor(inkEAnchor.TopLeft);
				widget.SetAnchorPoint(Vector2(0.0, 0.0));
				widget.SetMargin(inkMargin(x, y, 0.0, 0.0));
				break;
			case FovSentinelPosition.CenterLeft:
				widget.SetAnchor(inkEAnchor.CenterLeft);
				widget.SetAnchorPoint(Vector2(0.0, 0.5));
				widget.SetMargin(inkMargin(x, y, 0.0, 0.0));
				break;
			case FovSentinelPosition.CenterRight:
				widget.SetAnchor(inkEAnchor.CenterRight);
				widget.SetAnchorPoint(Vector2(1.0, 0.5));
				widget.SetMargin(inkMargin(0.0, y, x, 0.0));
				break;
			case FovSentinelPosition.BottomLeft:
				widget.SetAnchor(inkEAnchor.BottomLeft);
				widget.SetAnchorPoint(Vector2(0.0, 1.0));
				widget.SetMargin(inkMargin(x, 0.0, 0.0, y));
				break;
			case FovSentinelPosition.BottomRight:
				widget.SetAnchor(inkEAnchor.BottomRight);
				widget.SetAnchorPoint(Vector2(1.0, 1.0));
				widget.SetMargin(inkMargin(0.0, 0.0, x, y));
				break;
			default:
				widget.SetAnchor(inkEAnchor.TopRight);
				widget.SetAnchorPoint(Vector2(1.0, 0.0));
				widget.SetMargin(inkMargin(0.0, y, x, 0.0));
		}
	}

	private func PlayFadeIn(widget: ref<inkWidget>, opacity: Float) -> Void {
		if !IsDefined(widget) {
			return;
		}
		let alpha = new inkAnimTransparency();
		alpha.SetStartTransparency(0.0);
		alpha.SetEndTransparency(opacity);
		alpha.SetDuration(0.8);
		let anim = new inkAnimDef();
		anim.AddInterpolator(alpha);
		widget.SetOpacity(0.0);
		widget.PlayAnimation(anim);
	}

	private func NewText(name: CName, size: Int32, scale: Float, color: HDRColor, parent: ref<inkCompoundWidget>) -> ref<inkText> {
		let text = new inkText();
		text.SetName(name);
		text.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
		text.SetFontStyle(n"Medium");
		text.SetFontSize(FovSentinelRound(MaxF(1.0, Cast<Float>(size) * scale)));
		text.SetTintColor(color);
		text.SetFitToContent(true);
		text.Reparent(parent);
		return text;
	}

	private func Scaled(value: Float) -> Float = value * this.m_widgetScale;

	private func PanelScaled(value: Float) -> Float = value * this.m_panelScale;
}

public func FovSentinelNewPadlock(style: FovSentinelPadlockStyle, locked: Bool, size: Int32, color: HDRColor) -> ref<inkCanvas> {
	let canvas = new inkCanvas();
	canvas.SetSize(Vector2(Cast<Float>(FovSentinelRound(88.0 * Cast<Float>(size) / 118.0)), Cast<Float>(size)));

	let image = new inkImage();
	image.SetName(n"image");
	image.SetAtlasResource(FovSentinelPadlockAtlas(style));
	image.SetTexturePart(FovSentinelPadlockPart(locked, size));
	image.SetAnchor(inkEAnchor.Fill);
	image.SetTintColor(color);
	image.Reparent(canvas);
	return canvas;
}

public func FovSentinelPadlockAtlas(style: FovSentinelPadlockStyle) -> ResRef {
	switch style {
		case FovSentinelPadlockStyle.ChamferFull:
			return r"fovsentinel\\padlock_chamfer_full.inkatlas";
		case FovSentinelPadlockStyle.ChamferSolid:
			return r"fovsentinel\\padlock_chamfer_solid.inkatlas";
		case FovSentinelPadlockStyle.ChamferSolidClosed:
			return r"fovsentinel\\padlock_chamfer_solid_closed.inkatlas";
		case FovSentinelPadlockStyle.Round:
			return r"fovsentinel\\padlock_round.inkatlas";
		case FovSentinelPadlockStyle.RoundThin:
			return r"fovsentinel\\padlock_round_thin.inkatlas";
		case FovSentinelPadlockStyle.RoundBold:
			return r"fovsentinel\\padlock_round_bold.inkatlas";
		case FovSentinelPadlockStyle.RoundSolid:
			return r"fovsentinel\\padlock_round_solid.inkatlas";
		case FovSentinelPadlockStyle.RoundBrackets:
			return r"fovsentinel\\padlock_round_brackets.inkatlas";
		case FovSentinelPadlockStyle.RoundBracketsClosed:
			return r"fovsentinel\\padlock_round_brackets_closed.inkatlas";
		case FovSentinelPadlockStyle.RoundPill:
			return r"fovsentinel\\padlock_round_pill.inkatlas";
		case FovSentinelPadlockStyle.Square:
			return r"fovsentinel\\padlock_square.inkatlas";
		case FovSentinelPadlockStyle.SquareSoft:
			return r"fovsentinel\\padlock_square_soft.inkatlas";
	}
	return r"fovsentinel\\padlock_chamfer.inkatlas";
}

public func FovSentinelPadlockSolid(style: FovSentinelPadlockStyle, locked: Bool) -> Bool {
	switch style {
		case FovSentinelPadlockStyle.ChamferSolid:
		case FovSentinelPadlockStyle.RoundSolid:
			return true;
		case FovSentinelPadlockStyle.ChamferSolidClosed:
			return locked;
	}
	return false;
}

public func FovSentinelPadlockPart(locked: Bool, size: Int32) -> CName {
	let state = locked ? "locked" : "unlocked";
	return StringToName(s"\(state)_\(size)");
}

public func FovSentinelPadlockSize(height: Float) -> Int32 {
	let sizes: array<Int32> = [16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 44, 48, 52, 56, 60, 64, 72, 80, 88, 96, 104, 112, 120, 128];
	let best = sizes[0];
	for size in sizes {
		if AbsF(Cast<Float>(size) - height) < AbsF(Cast<Float>(best) - height) {
			best = size;
		}
	}
	return best;
}

public func FovSentinelScreenScale() -> Float {
	let size = ScreenHelper.GetScreenSize(GetGameInstance());
	if size.X <= 0.0 || size.Y <= 0.0 {
		return 1.0;
	}
	return MinF(size.X / 3840.0, size.Y / 2160.0);
}

public func FovSentinelColorValue(color: FovSentinelColor) -> HDRColor {
	switch color {
		case FovSentinelColor.Yellow:
			return HDRColor(0.949, 0.902, 0.286, 1.0);
		case FovSentinelColor.Orange:
			return HDRColor(1.0, 0.584, 0.2, 1.0);
		case FovSentinelColor.Red:
			return HDRColor(1.0, 0.341, 0.341, 1.0);
		case FovSentinelColor.Magenta:
			return HDRColor(0.949, 0.329, 0.835, 1.0);
		case FovSentinelColor.Green:
			return HDRColor(0.361, 0.949, 0.478, 1.0);
		case FovSentinelColor.White:
			return HDRColor(0.95, 0.95, 0.95, 1.0);
		case FovSentinelColor.Gray:
			return HDRColor(0.55, 0.57, 0.6, 1.0);
		default:
			return HDRColor(0.286, 0.902, 0.949, 1.0);
	}
}

public func FovSentinelRound(value: Float) -> Int32 {
	return value >= 0.0 ? Cast<Int32>(value + 0.5) : Cast<Int32>(value - 0.5);
}
