local CommonBattleFieldChangeSceneView = class("CommonBattleFieldChangeSceneView",
	function()
        return cc.Layer:create()
    end
)
CommonBattleFieldChangeSceneView.__index = CommonBattleFieldChangeSceneView

function CommonBattleFieldChangeSceneView:create(parent, change_type)
    local view = CommonBattleFieldChangeSceneView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "KingdomChange_face")
    CCLoadSprite:call("loadDynamicResourceByName", "KingdomChange1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "KingdomChange2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "KingdomChange3_face")
    CCLoadSprite:call("loadDynamicResourceByName", "KingdomChange4_face")
    CCLoadSprite:call("loadDynamicResourceByName", "KingdomChange5_face")
    CCLoadSprite:call("loadDynamicResourceByName", "KingdomChange6_face")
    Drequire("game.NationalWar.CommonBattleFieldChangeSceneView_ui"):create(view, 0)
    if view:initView(parent, change_type) then
        return view
    else
    	return nil
    end
end

function CommonBattleFieldChangeSceneView:initView(parent, change_type)
    local winsize = getWinSize()
    self:setContentSize(winsize)
    if not CCCommonUtilsForLua:isIosAndroidPad() then
        local w_s = winsize.width / self.ui.m_sprBg:getContentSize().width
        local h_s = winsize.height / self.ui.m_sprBg:getContentSize().height
        local s = math.max(w_s, h_s)
        self.ui.m_sprBg:setScaleX(s)
        self.ui.m_sprBg:setScaleY(s)        
    end
    self:setView(change_type)
    parent:addChild(self)
    SceneController:call("setChangeSceneType", BattleChangeType.None)
    return true
end

function CommonBattleFieldChangeSceneView:setView(change_type)
    if change_type == nil then
        return
    end

    local bg = CCCommonUtilsForLua:call("getParamByGroupAndKey", "kingdom_change", "type", tostring(change_type), "bg")
    local dec = CCCommonUtilsForLua:call("getParamByGroupAndKey", "kingdom_change", "type", tostring(change_type), "dec")
    local sf = CCLoadSprite:call("getSF",bg .. ".png")
    if sf then -- 有配置时
        self.ui.m_sprBg:setSpriteFrame(sf) 
    end
    if tonumber(change_type) == 12 then  --天空战场跳转
        self.ui.m_lblInfoDes:setColor(cc.c3b(67,68,73))
    else 
        self.ui.m_lblInfoDes:setColor(cc.c3b(236,220,170))
    end 
    self.ui.m_lblInfoDes:setString(getLang(dec))
    self.ui.m_lblInfoDes:setPositionY(50 - getWinSize().height/2)
end

return CommonBattleFieldChangeSceneView