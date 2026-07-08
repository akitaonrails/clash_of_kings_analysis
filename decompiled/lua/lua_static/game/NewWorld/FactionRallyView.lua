--集结功能
local CivFortressSuperRallyView = Drequire('game.CivFortress.CivFortressSuperRallyView')
local FactionRallyView = class('FactionRallyView', CivFortressSuperRallyView)

function FactionRallyView:create(cityIndex, marchType)
    local view = FactionRallyView.new()
    Drequire("game.CivFortress.CivFortressSuperRallyView_ui"):create(view, 0)
    if view:initView(cityIndex, marchType) == false then
        return nil
    end
    return view
end

function FactionRallyView:initView(cityIndex, marchType)
    self.super.initView(self, cityIndex)
    self.ui.m_descTxt:setString(getLang("52248029"))
    self.marchType = marchType
    return true
end

function FactionRallyView:getRallyTime()
    return require("game.NewWorld.FactionController").getInstance().factionFightTime
end

function CivFortressSuperRallyView:refreshView()
    local rallyTimeMinutes = self:getRallyTime()

    for k, v in pairs(rallyTimeMinutes) do
        local timeStr = tostring(v)..getLang("115133")
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btn"..k], timeStr)
    end

    self:onBtnEnable(true)
    self:refreshPercentRallyState()
    self:refreshSuperCampDesc()
end

function FactionRallyView:doMarchDeploy(idx)
    dump(idx, "FactionRallyView:doMarchDeploy idx is:")
	-- 集结
	WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, self.marchType, idx, "", 0, 1.0, 0, false, 0, self.isPercentRally)
    PopupViewController:call("removePopupView", self)
end

return FactionRallyView