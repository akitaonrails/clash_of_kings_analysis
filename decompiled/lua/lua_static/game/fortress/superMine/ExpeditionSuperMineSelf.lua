local ExpeditionSuperMineSelf = class("ExpeditionSuperMineSelf", Drequire("game.fortress.superMine.ExpeditionSuperMineView"))

function ExpeditionSuperMineSelf:create(cityIndex, tileData)
    local view = ExpeditionSuperMineSelf.new(cityIndex, tileData)
    if view:initView() then return view end
end

function ExpeditionSuperMineSelf:initView()
    self.ui.m_selfNode:setVisible(true)
    self.ui.m_allyNode:setVisible(false)
    self.ui.m_foeNode:setVisible(false)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_recallBtn, getLang("600081"))
    self.ui.m_pointReduceTxt:setString(getLang("600091"))

    return true
end

function ExpeditionSuperMineSelf:onClickRecall()
    local uuid = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
    if uuid == "" then
        dump("occur error")
        return 
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(uuid)), "marchId")
    WorldMapView:call("afterMarchCancel", dict)

    self:call("closeSelf")
end

return ExpeditionSuperMineSelf