
local integrateSignInCell = class("integrateSignInCell",
    function()
        return cc.Layer:create()
    end
)
integrateSignInCell.__index = integrateSignInCell

function integrateSignInCell:create (info, signed, ctl)
    local view = integrateSignInCell.new()
    Drequire("game.WelfareIntegrate.signIn.integrateSignInCell_ui"):create(view, 0)
    view.ctl = ctl
    if view:initView(info, signed) then
        return view
    end
    return false
end

--构造
function integrateSignInCell:ctor ()
    Drequire("game.WelfareIntegrate.signIn.integrateSignInController")

    local function onNodeEvent (event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    
    self:registerScriptHandler(onNodeEvent)
end

function integrateSignInCell:addTodayParticle(isToday)
    self.ui.m_newParticleNode:removeAllChildren()
    if isToday then 
        for j=0,2 do
            local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(j))
            particle:setScale(1.01)
            self.ui.m_newParticleNode:addChild(particle, -1)
        end
    end
    self.ui.m_newParticleNode:setVisible(isToday)
end

function integrateSignInCell:onEnter ()

end

function integrateSignInCell:onExit ()

end

 -- "integrateSignInCell:initView+++" = {
 --     "day"          = 9
 --     "goods_id"     = "200206"
 --     "goods_num"    = "10"
 --     "id"           = "30020040"
 --     "isToday"      = false
 --     "month"        = "5"
 --     "monthly_card" = "1"
 --     "passed"       = true
 --     "quality"      = 1
 --     "reward"       = "251002"
 --     "year"         = "2018"
 -- }

function integrateSignInCell:initView (info)
    -- dump(info, "integrateSignInCell:initView+++")
    self.info = info
    -- self.rewardId = info.reward
    self.ui.m_spCheck:setVisible(info.passed)
    if not info.signed then
        self.ui.m_spCheck:setSpriteFrame(CCLoadSprite:call('loadResource', 'red_no.png'))
    end
    if info.isToday and info.signed then
        self.ui.m_spCheck:setVisible(true)
    end
    if not info.monthly_card or tonumber(info.monthly_card) < 2 then
        self.ui.m_spDouble:setVisible(false)
    end
    local bgSprName =  CCCommonUtilsForLua:call("getToolBgByColor", info.quality)
    self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call('loadResource', bgSprName))

    self:refreshReward()

    -- self.ui.m_particleNode:setVisible(info.isToday)
    self:addTodayParticle(info.isToday)
    
    local tlayer = cc.Layer:create()
    self:addChild(tlayer)
    self.touchlayer = tlayer
    self.startTouchPt = cc.p(0, 0)
    local function touchHandle (eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    tlayer:registerScriptTouchHandler(touchHandle)
    tlayer:setTouchEnabled(true)
    tlayer:setSwallowsTouches(false)

    return true
end

function integrateSignInCell:refreshCellQuick(info, isLostSignIn)
    if self.isLostSignIn ~= isLostSignIn then
        self.isLostSignIn = isLostSignIn
        self:refreshReward()
    end
    -- dump(info, "integrateSignInCell:refreshCellQuick+++")
    local icon_node = self.icon_node
    if not info or not icon_node then 
        dump("error118+++")
        return
    end
    self.info = info
    self.ui.m_spCheck:setVisible(info.passed)
    if not info.signed then
        if not isLostSignIn then 
            self.ui.m_spCheck:setSpriteFrame(CCLoadSprite:call('loadResource', 'red_no.png'))
        else
            self.ui.m_spCheck:setVisible(false)
        end
    else
        self.ui.m_spCheck:setSpriteFrame(CCLoadSprite:call('loadResource', 'green_yes.png'))
    end
    if info.isToday and info.signed then
        self.ui.m_spCheck:setVisible(true)
    end
end

function integrateSignInCell:refreshReward ()
    if not self.info then 
        return
    end

    local itemData = {
        type = 0,
        itemId = self.info.goods_id,
        num = tonumber(self.info.goods_num)
    }
    local icon_node = CCNode:create()
    local iconSize = 80
    local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
    -- if passed, Do not show item info
    LibaoCommonFunc.createItemInfoShow(itemData, icon_node, iconSize, nil, nil, nil, true)
    if self.info.monthly_card and tonumber(self.info.monthly_card) >= 2 and icon_node:getChildByName('touchLayer') then
        icon_node:getChildByName('touchLayer').extraTxt = _lang('9200261')
    end
    self.ui.m_spRwd:removeAllChildren()
    self.ui.m_spRwd:addChild(icon_node)

    if (self.info.passed and not self.isLostSignIn)
         or (self.isLostSignIn and (not self.info.passed or self.info.signed)) then
        CCCommonUtilsForLua:call("setSpriteGray", icon_node:getChildByTag(GOODS_ICON_TAG), true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spBg, true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spDouble, true)
        if icon_node:getChildByTag(GOODS_NUM_LBL_TAG) then
            icon_node:getChildByTag(GOODS_NUM_LBL_TAG):setVisible(false)
            icon_node:getChildByTag(GOODS_NUM_BG_TAG):setVisible(false)
        end
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spBg, false)
    end
    icon_node:getChildByTag(GOODS_BG_TAG):setVisible(false)
    icon_node:getChildByTag(GOODS_ICON_TAG):setScale(0.7)
    self.ui.m_labelPoint:setString(self.info.goods_num)
    self.icon_node = icon_node
end

function integrateSignInCell:onTouchBegan(x, y)
    self.touchType = nil
    if self.isLostSignIn and self.info.passed and not self.info.signed then
        if touchInside(self.ui.m_spBg, x, y) then
            self.touchType = 1
        end
    end
    return true
end

function integrateSignInCell:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_spBg, x, y) then
        self.touchType = nil
        local tbl = {day = self.info.day}
        self.ctl:getLostSignEvent():emit(tbl)
    end
end

return integrateSignInCell

