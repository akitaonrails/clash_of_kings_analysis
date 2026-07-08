
local CreatorHeroView = class("CreatorHeroView", 
	function()
        return cc.Layer:create()
	end
	)
CreatorHeroView.__index =  CreatorHeroView

local ani_type_share = 1
local ani_type_sign = 2
function CreatorHeroView:create(viewSize)
 local view = CreatorHeroView.new()
    Drequire("game.WelfareIntegrate.creatorHero.integrateCreatorHeroView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function CreatorHeroView:initView(viewSize)
	-- dump("CreatorHeroView:initView+++")
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    self.CreatorHeroDataController = require("game.WelfareIntegrate.creatorHero.CreatorHeroController").getInstance()
    local itemData = {}
    itemData.actCtrl = self.CreatorHeroDataController
    local scrollView = cc.ScrollView:create()
    self.ui.m_listNode:removeAllChildren()
    local viewSize = self.ui.m_listNode:getContentSize()
    -- 适配iphoneX
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        viewSize.height = viewSize.height - Cocos_iPhoneXBottomSpace
        self.ui.m_listNode:setPositionY(self.ui.m_listNode:getPositionY() + Cocos_iPhoneXBottomSpace)
        self.ui.m_nodeBottom:setPositionY(Cocos_iPhoneXBottomSpace)
    end
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)
    local subView = Drequire("game.WelfareIntegrate.creatorHero.integrateCreatorHeroCell"):create(itemData, self)
    self.subView = subView
    scrollView:addChild(subView)
    local contentSize = subView:getContentSize()
    scrollView:setContentSize(contentSize)
    scrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))

    local picName = "creatorHeroHeart.png"
    self.ui.m_sprHeartSign:setSpriteFrame(CCLoadSprite:call("loadResource", picName)) 
    self.ui.m_sprHeartShare:setSpriteFrame(CCLoadSprite:call("loadResource", picName)) 

    local worldTime = getWorldTime()
    local lastLogTime = cc.UserDefault:getInstance():getIntegerForKey("last_creator_hero_heart_time", 0)
    if lastLogTime == 0 or (worldTime > (lastLogTime + 24*60*60)) then 
        cc.UserDefault:getInstance():setIntegerForKey("last_creator_hero_heart_time", worldTime)
    end
    
    self.ui.m_signBtn:setVisible(false)
    self.ui.m_signTipNode:setVisible(false)
    self.ui.m_shareBtn:setPositionX(0)
    self.ui.m_shareTipNode:setPositionX(-20)

    return true
end

function CreatorHeroView:onEnter()
    registerScriptObserver(self, self.onCreatorHeroInfoMsg, "generalsfavorability.data")
    registerScriptObserver(self, self.onCreatorHeroSignMsg, "generalsfavorability.sign")
    registerScriptObserver(self, self.onCreatorHeroShareMsg, "generalsfavorability.share")
    registerScriptObserver(self, self.onCreatorHeroRewardMsg, "generalsfavorability.reward") 
    registerScriptObserver(self, self.onCreatorHeroInfoMsg, "generalsfavorability.donotbuy")
    self.CreatorHeroDataController:pullAllData()
end

function CreatorHeroView:onExit()
    unregisterScriptObserver(self, "generalsfavorability.data")
    unregisterScriptObserver(self, "generalsfavorability.sign")
    unregisterScriptObserver(self, "generalsfavorability.share")
    unregisterScriptObserver(self, "generalsfavorability.reward")
    unregisterScriptObserver(self, "generalsfavorability.donotbuy")
end

function CreatorHeroView:onTouchBegan(x, y)
    return true
end

function CreatorHeroView:onTouchMoved(x, y)
end

function CreatorHeroView:onTouchEnded(x, y)

end

function CreatorHeroView:showAni(aniType)
    local tblPostions = {}
    local heartSignPos = self.ui.m_sprHeartSign:convertToWorldSpace(cc.p(0,0))
    local heartSharePos = self.ui.m_sprHeartShare:convertToWorldSpace(cc.p(0,0))
    tblPostions[ani_type_sign] = {heartSignPos.x+18, heartSignPos.y+15}
    tblPostions[ani_type_share] = {heartSharePos.x+18, heartSharePos.y+15}
    local toPos = self.topHeartNode:convertToWorldSpace(cc.p(0,0))
    local toX = toPos.x
    local toY = toPos.y
    local angle = 0
    local beziercofig = {}
    beziercofig[1] = cc.p(toX,toY)
    beziercofig[2] = cc.p(toX,toY)
    local useTime = 0.5
    beziercofig[3] = cc.p(toX, toY)
    local forward = cc.BezierTo:create(useTime, beziercofig)
    forward = tolua.cast(forward, "cc.ActionInterval")
    local s1 = cc.Sequence:create(forward ,cc.DelayTime:create(0.01))
    local s2 = cc.Sequence:create(cc.RotateTo:create(useTime*0.7, angle))
    local spawn = cc.Spawn:create(s1,s2)
    local aniNode = CCNode:create()
    self:addChild(aniNode)
    aniNode:setPosition(tblPostions[aniType][1],tblPostions[aniType][2])
    iconName = "creatorHeroHeart.png"
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
    aniNode:addChild(iconSpr)
    local action = cc.Sequence:create(spawn, cc.Hide:create())
    aniNode:runAction(action)
end

function CreatorHeroView:onCreatorHeroInfoMsg( )
    -- dump("CreatorHeroView:onCreatorHeroInfoMsg+++") 
    self.subView:updateView()
    self:updateView()
end

function CreatorHeroView:onCreatorHeroSignMsg( )
    -- dump("CreatorHeroView:onCreatorHeroSignMsg+++") 
    self:showAni(ani_type_sign)
    self.subView:updateView()
    self:updateView()
end

function CreatorHeroView:onCreatorHeroShareMsg( )
    -- dump("CreatorHeroView:onCreatorHeroShareMsg+++") 
    self:showAni(ani_type_share)
    self.subView:updateView()
    self:updateView()
end

function CreatorHeroView:onCreatorHeroRewardMsg( )
    -- dump("CreatorHeroView:onCreatorHeroRewardMsg+++") 
    self.subView:updateView()
    self:updateView()
    if self.CreatorHeroDataController.hasGotEquip then 
        local id = self.CreatorHeroDataController.equipmentId
        local t = EquipmentController:call("getInstance"):getMyEquipsByEquipId(tonumber(id))
        if #t > 0 then
            local delayTime = cc.DelayTime:create(2)
            local callfun = cc.CallFunc:create(function()
                local view = EquipFinishView:call("create", tonumber(id), t[1])
                PopupViewController:call("addPopupView", view)
                -- 180234=我在造物者专属英雄活动中获得了{0}
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("180234"), "newChatDialog")
                CCSafeNotificationCenter:postNotification("Msg.EquipFinishView.Set.View.Property",dict)

            end)
            self:runAction(cc.Sequence:create(delayTime, callfun))
        end
    end
end


-- 180188=签到
-- 180189=分享
-- 180190=已签到
-- 180191=已分享
function CreatorHeroView:updateView( )
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_signBtn, getLang("180188"))    
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("180189"))   
    self.ui.m_labelSign:setString("+"..self.CreatorHeroDataController.signAddScore)
    self.ui.m_labelShare:setString("+"..self.CreatorHeroDataController.shareAddScore)
    self.ui.m_signBtn:setEnabled(not self.CreatorHeroDataController.hasSigned)
    self.ui.m_shareBtn:setEnabled(not self.CreatorHeroDataController.hasShared)
    self.subView:updateView()
end

function CreatorHeroView:onSignBtnClick()
    -- self:showAni(ani_type_sign)
    if self.CreatorHeroDataController.isHeartFull then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("180225"))
        return 
    end
    self.CreatorHeroDataController:reqSign()
end

function CreatorHeroView:onShareBtnClick()
    if self.CreatorHeroDataController.isHeartFull then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("180225"))
        return 
    end
    self.CreatorHeroDataController.isShareing = true
    self.subView:updateView()
    local function callback( tblData )
        local shareType = -9    --无效值 
        local shareResult = -9  --无效值 shareResult: 成功-1 失败-2 取消-3
        if tblData then 
            shareType = tblData.shareType
            shareResult = tblData.shareResult
        end
        if shareResult == 1 then 
            self.CreatorHeroDataController:reqShare()
        end
    end
    local view = Drequire("game.CommonPopup.CommonShareView"):create(1, "30005114", nil, callback, "CreatorHero")
    if view and view:hasAnyShareChannel() then
        PopupViewController:addPopupView(view)	
    else
        callback({shareResult=1,shareType = -1})
    end
end

return CreatorHeroView



