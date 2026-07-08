local DragonSoulTreasureViewCell = class("DragonSoulTreasureViewCell",cc.Node)

function DragonSoulTreasureViewCell:ctor(index)
	Drequire("game.NewDragon.NewDragon_V2.DragonSoulTreasureViewCell_ui"):create(self, 0)
    self.controller =  require("game.NewDragon.NewDragon_V2.DragonSoulTreasureCtr").getInstance()
    self.index = index	
    self.ui.m_btnDig:setEnabled(false)
end

function DragonSoulTreasureViewCell:create(index)    
	return DragonSoulTreasureViewCell.new(index)
end

function DragonSoulTreasureViewCell:refreshCell()
    local isDig = self.controller.gotList[tostring(self.index)] ~= nil
    self.ui.m_btnDig:setEnabled(not isDig)
    self.ui.m_nodeItem:setVisible(isDig)
    self.ui.m_nodeDefault:setVisible(not isDig)
    if not isDig then
        local spr = self.ui.m_nodeDefault:getChildByTag(1)
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("BG_longhun.png")
        if sf and spr then
            spr:setSpriteFrame(sf)
        end
    end  
    --创建item
    if isDig then
        self.ui.m_nodeItem:removeAllChildren()
        self.controller:createDragonSkillInfoShow(self.controller.gotList[tostring(self.index)], 90, self.ui.m_nodeItem,true)
    end        

    ---刷新 龙魂价钱
    local money = self.controller.digCost == 0 and getLang("139381") or self.controller.digCost
    self.ui.m_lbDigPrice:setString(money)

    if self.index == 0 then 
        LuaScriptGuideController:getInstance():addUI("DragonTreasure_INF_1", self.ui.m_btnDig)
    end 
end
     
function DragonSoulTreasureViewCell:createDragonSkill(skillId,parentNode)
	local pic = CCCommonUtilsForLua:call("getIcon",skillId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 55, true)
    local quality = CCCommonUtilsForLua:call("getPropById", skillId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 55, true)
    parentNode:removeAllChildren()
    parentNode:addChild(sprBg)
    parentNode:addChild(spr)
end

function DragonSoulTreasureViewCell:onClickDigBtn( pSender, event) 
    if self.controller.soulNum  < self.controller.digCost then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198")) 
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("215607")
        PopupViewController:call("addPopupView", view)
        return 
    end
    self.ui.m_btnDig:setEnabled(false)
    self.controller:reqDigData(self.index - 1 )  
end

function DragonSoulTreasureViewCell:onEnter( )
   registerScriptObserver(self,self.showCardAni,"DragonSoulTreasureViewCell_showCard")
   registerScriptObserver(self,self.refreshCell,"DragonSoulTreasureViewCell_refresh")   
end

function DragonSoulTreasureViewCell:onExit( )
    unregisterScriptObserver(self,"DragonSoulTreasureViewCell_showCard")
    unregisterScriptObserver(self,"DragonSoulTreasureViewCell_refresh")
end

--播放抽卡动画
function DragonSoulTreasureViewCell:showCardAni(Ref)
    --刷新 龙魂价钱
    local money = self.controller.digCost == 0 and getLang("139381") or self.controller.digCost
    self.ui.m_lbDigPrice:setString(money)
    --检查
    if nil == Ref then
        return
    end
    local index = Ref:getValue() or -1
    if index + 1 ~= self.index then
        return
    end

    --播放动画
    local clash_frameTbl = {}
    local spriteFramNames = {
        "DragonSoulTreasureBroken_1"
        ,"DragonSoulTreasureBroken_2"
        ,"DragonSoulTreasureBroken_2"
        ,"DragonSoulTreasureBroken_3"
        ,"DragonSoulTreasureBroken_3"
        ,"DragonSoulTreasureBroken_3"
        ,"DragonSoulTreasureBroken_4"
        ,"DragonSoulTreasureBroken_4"
        ,"DragonSoulTreasureBroken_5"
        ,"DragonSoulTreasureBroken_6"
    }
    for k,v in pairs(spriteFramNames) do
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(v..".png")
        if sf then
            clash_frameTbl[#clash_frameTbl+1] = sf
        else
            break
        end
    end
    local moveAnimation = cc.Animation:createWithSpriteFrames(clash_frameTbl, 0.08)
    local frameAnimate = cc.Animate:create(moveAnimation)
    local func = cc.CallFunc:create(function()
        local skillId = self.controller.gotList[tostring(self.index)] or ""
        if skillId ~= "" then
            local flyTab = {
                {
                    type = tostring(RewardTypeConfig.R_DRAGON_SKILL_ID) --技能类型
                    ,value = {
                        id = skillId
                        ,num = "1"
                    }
                }
            }
            createTableFlyReward(flyTab, false)
        end
        self:refreshCell()
    end)
    local seq = cc.Sequence:create(frameAnimate,func)
    local spr = self.ui.m_nodeDefault:getChildByTag(1)
    if spr then
        spr:runAction(seq)
    else
        self:refreshCell()
    end
end

return DragonSoulTreasureViewCell