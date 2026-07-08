local HeroGatherView =class("HeroGatherView",PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
function HeroGatherView:create(viewSize)
    local view =HeroGatherView:new()
    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/HeroGather_face.plist')
    Drequire("game.activity.HeroGather.HeroGatherView_ui"):create(view,0)
    if view:initView(viewSize) == false then
        return nil
    end
    return view
end

function HeroGatherView:onEnter()
    registerScriptObserver(self,self.refreshUI,"HeroGather_refreshUI")
    registerScriptObserver(self,self.openBox,"HeroGatherView:openBox")
end

function HeroGatherView:onExit()
    unregisterScriptObserver(self,"HeroGather_refreshUI")
    unregisterScriptObserver(self,"HeroGatherView:openBox")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end
function HeroGatherView:ctor()
    self.ctrl =require("game.activity.HeroGather.HeroGatherController").getInstance()
    self.heroNum =0
end

function HeroGatherView:initView(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "General_100")
    self.touchLayer =cc.Layer:create()
    self:addChild(self.touchLayer,-1)

    local function touchHandle(eventType, x, y)
        if eventType =='began' then
            return self:onTouchBegan(x, y)
        elseif eventType =='moved' then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(true)
    self:initAnimAndParNode()
    self.ui.m_lbnode1:setVisible(false)
    self.ui.m_lbnode2:setVisible(false)
    self.ui.m_TopDesc:setVisible(false)
    self.ctrl:reqData()
    self.ui.m_titleTxt:setString(getLang("683860"))
    self.ui.m_lbDesc:setString(getLang("683863"))
    self.ui.m_checkBox1:setVisible(false)
    self.ui.m_checkBox2:setVisible(false)
    self.ui.m_nodeBox:setVisible(false)

    self.ui.m_HeroSpinebehind1:setVisible(false)
    self.ui.m_HeroSpinebehind2:setVisible(false)
    self.ui.m_HeroSpinefront1:setVisible(false)
    self.ui.m_HeroSpinefront2:setVisible(false)
end

--特殊特效动画在这里添加
function HeroGatherView:initAnimAndParNode( )
    local animaObj = Utils.createSpineLocal('Spine/Dungeon/HeroGather_spine', nil, 'Dungeon_face/sk_HeroGather_spine')
    if animaObj then
        self.ui.m_spineNode:addChild(animaObj)
        self.m_animaObj = animaObj
    end

    local animaObjBox = Utils.createSpineLocal('Spine/Dungeon/HeroGather_Box', nil, 'Dungeon_face/sk_HeroGather_Box')
    if animaObjBox then
        self.ui.m_spineBox:addChild(animaObjBox)
        self.m_animaObjBox = animaObjBox
    end

    local animaObjHerofront1 = Utils.createSpineLocal('Spine/Dungeon/HeroGather_Hero', nil, 'Dungeon_face/sk_HeroGather_Hero')
    if animaObjHerofront1 then
        self.ui.m_HeroSpinefront1:addChild(animaObjHerofront1)
        animaObjHerofront1:setAnimation(0,'RWqian',true)
        self.m_animaObjHerofront1 = animaObjHerofront1
    end
    local animaObjHerobehind1 = Utils.createSpineLocal('Spine/Dungeon/HeroGather_Hero', nil, 'Dungeon_face/sk_HeroGather_Hero')
    if animaObjHerobehind1 then
        self.ui.m_HeroSpinebehind1:addChild(animaObjHerobehind1)
        animaObjHerobehind1:setAnimation(0,'RWhou',true)
        self.m_animaObjHerobehind1 = animaObjHerobehind1
    end
    local animaObjHerofront2 = Utils.createSpineLocal('Spine/Dungeon/HeroGather_Hero', nil, 'Dungeon_face/sk_HeroGather_Hero')
    if animaObjHerofront2 then
        self.ui.m_HeroSpinefront2:addChild(animaObjHerofront2)
        animaObjHerofront2:setAnimation(0,'RWqian',true)
        self.m_animaObjHerofront2 = animaObjHerofront2
    end
    local animaObjHerobehind2 = Utils.createSpineLocal('Spine/Dungeon/HeroGather_Hero', nil, 'Dungeon_face/sk_HeroGather_Hero')
    if animaObjHerobehind2 then
        self.ui.m_HeroSpinebehind2:addChild(animaObjHerobehind2)
        animaObjHerobehind2:setAnimation(0,'RWhou',true)
        self.m_animaObjHerobehind2 = animaObjHerobehind2
    end
end

function HeroGatherView:refreshUI()
    if self.ctrl.m_time then
        self:refreshNewView()
    else
        self:refreshView()
    end
end


function HeroGatherView:refreshView()

    self.ui.m_lbTopDesc:setString(getLang("683862"))

    self.ui.m_lbTalk1:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self.ctrl.m_HeroId[1], "general_desc")))
    self.ui.m_lbTalk2:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self.ctrl.m_HeroId[2], "general_desc")))
    self.ui.m_lbTalk1:setColor(cc.c3b(0,0,0))
    self.ui.m_lbTalk2:setColor(cc.c3b(0,0,0))

    self.ui.m_lbHero1:setColor(cc.c3b(151,132,97))
    self.ui.m_lbHero2:setColor(cc.c3b(151,132,97))
    self.ui.m_lbnode1:setVisible(false)
    self.ui.m_lbnode2:setVisible(false)
    local backText = "<s 20><h " .. getLang("683866") .. "@1>"
    local backLabel = IFHyperlinkText:call("create",backText,cc.size(450,0),true)
    backLabel:setAnchorPoint(cc.p(0.5,0.5))
    self.ui.m_back:removeAllChildren()
	self.ui.m_back:addChild(backLabel)
    backLabel:setPosition(0, 0)
    local function onRegisterBack() 
        self:onClickBack() 
    end
    local handlerBack = self:registerHandler(onRegisterBack)
    backLabel:call("SetHyperlinkTextClickLuaCallback", handlerBack)

    self._config =CCCommonUtilsForLua:call("getPropByIdGroup", "general_choice_setting", "40970001", "k1")
    local _list =string.split(self._config, '|')
    for i,v in ipairs(_list) do
        local _id = string.split(v, ';')
        if self.ctrl.m_HeroId[1]== tostring(_id[1]) then
            self.body1 = tostring(_id[3])
        end
        if self.ctrl.m_HeroId[2]== tostring(_id[1]) then
            self.body2 = tostring(_id[3])
        end
    end


    local heroSpr1 = HeroManager.createHeroBody(self.ctrl.m_HeroId[1], 0,self.body1, true)
    heroSpr1:setScale(0.4)
    self.ui.m_nodeHero1:addChild(heroSpr1)
    local heroSpr2 = HeroManager.createHeroBody(self.ctrl.m_HeroId[2], 0,self.body2, true)
    heroSpr2:setScale(0.4)
    self.ui.m_nodeHero2:addChild(heroSpr2) 
    self.ui.m_lbHero1:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self.ctrl.m_HeroId[1], "name")))
    self.ui.m_lbHero2:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self.ctrl.m_HeroId[2], "name")))

    self.ui.m_getBtn:setVisible(false)

    self.ui.m_checkBoxNode:setVisible(false)
    self.ui.m_TopDesc:setVisible(false)
    self.ui.m_Hero1:setScale(0.1)
    self.ui.m_Hero2:setScale(0.1)
    self.ui.m_Hero1:setVisible(false)
    self.ui.m_Hero2:setVisible(false)

    self.ui.m_node:runAction(cc.Sequence:create(
        cc.CallFunc:create(function()--播放初始spine
            if self.m_animaObj then
                self.m_animaObj:setAnimation(0,'start',false)
            end
        end),
        cc.DelayTime:create(35/30),
        cc.CallFunc:create(function()
            self.ui.m_Hero1:setVisible(true)
            self.ui.m_Hero2:setVisible(true)
            local ScaleTo1 = cc.ScaleTo:create(0.8, 1)
            local ScaleTo2 = cc.ScaleTo:create(0.8, 1)
            self.ui.m_Hero1:runAction(ScaleTo1)
            self.ui.m_Hero2:runAction(ScaleTo2)
            if self.m_animaObj then
                self.m_animaObj:setAnimation(0,'circulate',true)
            end
        end),
        cc.DelayTime:create(2),
        cc.CallFunc:create(function()--英雄一说话
            self.ui.m_lbnode1:setVisible(true)
            self.ui.m_lbnode2:setVisible(false)
            self.ui.m_checkBox2:setVisible(false)
            self.ui.m_checkBox1:setVisible(true)
            self.ui.m_HeroSpinebehind1:setVisible(true)
            self.ui.m_HeroSpinebehind2:setVisible(false)
            self.ui.m_HeroSpinefront1:setVisible(true)
            self.ui.m_HeroSpinefront2:setVisible(false)
            self.ui.m_Hero2:setScale(1.0)
            self.ui.m_Hero1:setScale(1.2)
            self.ui.m_lbnode1:setVisible(true)
            self.ui.m_lbnode2:setVisible(false)
            self.ui.m_lbHero1:setColor(cc.c3b(236,220,170))
            self.ui.m_lbHero2:setColor(cc.c3b(151,132,97))
            self.ui.m_lbTopDesc:setVisible(false)
        end),
        cc.DelayTime:create(1.0),
        cc.CallFunc:create(function()--英雄二说话
            self.ui.m_lbnode1:setVisible(false)
            self.ui.m_lbnode2:setVisible(true)
            self.ui.m_checkBox2:setVisible(true)
            self.ui.m_checkBox1:setVisible(false)
            self.ui.m_HeroSpinebehind1:setVisible(false)
            self.ui.m_HeroSpinebehind2:setVisible(true)
            self.ui.m_HeroSpinefront1:setVisible(false)
            self.ui.m_HeroSpinefront2:setVisible(true)
            self.ui.m_Hero1:setScale(1.0)
            self.ui.m_Hero2:setScale(1.2)
            self.ui.m_lbnode1:setVisible(false)
            self.ui.m_lbnode2:setVisible(true)
            self.ui.m_lbHero1:setColor(cc.c3b(151,132,97))
            self.ui.m_lbHero2:setColor(cc.c3b(236,220,170))
        end),
        cc.DelayTime:create(1.0),
        cc.CallFunc:create(function()--按钮出现，两个英雄都停止说话
            self.ui.m_checkBoxNode:setVisible(true)
            self.ui.m_TopDesc:setVisible(true)
            self.ui.m_lbnode1:setVisible(false)
            self.ui.m_lbnode2:setVisible(false)
            self.ui.m_getBtn:setVisible(true)
            self.ui.m_checkBox2:setVisible(false)
            self.ui.m_HeroSpinebehind2:setVisible(false)
            self.ui.m_HeroSpinefront2:setVisible(false)
            self.ui.m_Hero2:setScale(1)
            self.ui.m_lbHero1:setColor(cc.c3b(151,132,97))
            self.ui.m_lbHero2:setColor(cc.c3b(151,132,97))
            self.ui.m_lbBtn:setString(getLang("683864"))
            self.ui.m_lbTopDesc:setVisible(true)
        end)
    ))
end
--右下角超链接进入
function HeroGatherView:onClickBack()
    self:call("closeSelf")
end

function HeroGatherView:onClickHero1()
    --点击第一个英雄后显示例子，展示气泡
    self.ui.m_checkBox2:setVisible(false)
    self.ui.m_checkBox1:setVisible(true)
    self.ui.m_HeroSpinebehind1:setVisible(true)
    self.ui.m_HeroSpinebehind2:setVisible(false)
    self.ui.m_HeroSpinefront1:setVisible(true)
    self.ui.m_HeroSpinefront2:setVisible(false)
    self.ui.m_Hero2:setScale(1.0)
    self.ui.m_Hero1:setScale(1.2)
    self.ui.m_lbnode1:setVisible(true)
    self.ui.m_lbnode2:setVisible(false)
    self.ui.m_lbHero1:setColor(cc.c3b(236,220,170))
    self.ui.m_lbHero2:setColor(cc.c3b(151,132,97))
    self.ctrl.SelectHeroId =1
    self.ui.m_lbTopDesc:setVisible(false)
end

function HeroGatherView:onClickHero2()
    --点击第二个英雄后显示粒子，展示气泡
    self.ui.m_checkBox2:setVisible(true)
    self.ui.m_checkBox1:setVisible(false)
    self.ui.m_HeroSpinebehind1:setVisible(false)
    self.ui.m_HeroSpinebehind2:setVisible(true)
    self.ui.m_HeroSpinefront1:setVisible(false)
    self.ui.m_HeroSpinefront2:setVisible(true)
    self.ui.m_Hero1:setScale(1.0)
    self.ui.m_Hero2:setScale(1.2)
    self.ui.m_lbnode1:setVisible(false)
    self.ui.m_lbnode2:setVisible(true)
    self.ui.m_lbHero1:setColor(cc.c3b(151,132,97))
    self.ui.m_lbHero2:setColor(cc.c3b(236,220,170))
    self.ctrl.SelectHeroId =2
    self.ui.m_lbTopDesc:setVisible(false)
end

--集结按钮
function HeroGatherView:onClickGather()
    --可领取后的逻辑
    if self.ctrl.m_time then
        --领取奖励，进入引导，页面缩小，关闭入口icon
        self.ctrl:reqReceiveData()
        self.ui.m_node:runAction(cc.Sequence:create(
            cc.ScaleTo:create(1,0.1),
            -- cc.CallFunc:create(function()
            --     self:call("closeSelf")
            -- end),
            -- cc.DelayTime:create(1.0),
            cc.CallFunc:create(function()
                self._config =CCCommonUtilsForLua:call("getPropByIdGroup", "general_choice_setting", "40970001", "k1")
                local _list =string.split(self._config, '|')
                for i,v in ipairs(_list) do
                    local _id = string.split(v, ';')
                    if self.ctrl.m_HeroId[1]== tostring(_id[1]) then
                        self.guideId = tostring(_id[2])
                    end
                end
            end),
            cc.CallFunc:create(function()
                self:call("closeSelf")
            end)
        ))
        self.ctrl:tryDestroyIcon()
    else
        if not self.ctrl.SelectHeroId then
            LuaController:flyHint("","",getLang("683870"))
            return
        end 
        self.ctrl:reqChoiceData(self.ctrl.m_HeroId[self.ctrl.SelectHeroId])
    end
end

function HeroGatherView:refreshNewView()
    if not self.v_scheduleId and self.ctrl.m_time > getTimeStamp() then
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
        self:updateStamp()
    end
    self.m_animaObjBox:setAnimation(0,'animation',true)
    self.m_animaObj:setAnimation(0,'circulate',true)
    self.ui.m_nodeHero1:removeAllChildren()
    self.ui.m_lbTalk1:setColor(cc.c3b(0,0,0))
    self.ui.m_nodeBox:setVisible(true)
    self.ui.m_Hero1:setScale(1.2)
    self.ui.m_Hero2:setVisible(false)
    self.ui.m_lbnode2:setVisible(false)
    self.ui.m_HeroSpinebehind1:setVisible(true)
    self.ui.m_HeroSpinefront1:setVisible(true)
    self.ui.m_lbDesc:setVisible(false)
    self.ui.m_nodeBox:setScale(0.8)
    self.ui.m_Hero1:setPosition(ccp(0,0))
    self.ui.m_lbnode1:setVisible(true)
    self.ui.m_lbTalk1:setString(getLang("683869"))
    self._config =CCCommonUtilsForLua:call("getPropByIdGroup", "general_choice_setting", "40970001", "k1")
    local _list =string.split(self._config, '|')
    for i,v in ipairs(_list) do
        local _id = string.split(v, ';')
        if self.ctrl.m_HeroId[1]== tostring(_id[1]) then
            self.body1 = tostring(_id[3])
        end
    end
    local heroSpr1 = HeroManager.createHeroBody(self.ctrl.m_HeroId[1], 0,self.body1, true)
    heroSpr1:setScale(0.4)
    self.ui.m_nodeHero1:addChild(heroSpr1)
    self.ui.m_nodeHero1:setPosition(ccp(0,-210))

    self.ui.m_lbHero1:setString(getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", self.ctrl.m_HeroId[1], "name")))
    self.ui.m_HeroTouchBtn1:setVisible(false)
    self.ui.m_HeroTouchBtn2:setVisible(false)
    self.ui.m_checkBoxNode:setVisible(false)
    self.ui.m_lbBtn:setString(getLang("683867"))
    self.ui.m_getBtn:setEnabled(false)
    self.ui.m_back:setVisible(false)

    local _stamp = getTimeStamp()
    local _time =  self.ctrl.m_time - _stamp
    if _time <=0 then 
        self:rewardView()
    end
end

--右上角关闭按钮
function HeroGatherView:onCloseButtonClick()
    self:call("closeSelf")

end

function HeroGatherView:onTouchBegan(x, y)
    return true
end
function HeroGatherView:onTouchMoved(x, y)
end

function HeroGatherView:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self:openBox()
    end
end

function HeroGatherView:openBox()
    local  reward = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.ctrl.m_rewardId))
    local view = Drequire("commonView.RewardListShowView"):create({
        rewardId = self.ctrl.m_rewardId, 
        reward= reward,
    })
    if  table.isNilOrEmpty(reward) then
        GlobalData:call("shared"):call("requestRewardData", self.ctrl.m_rewardId)
    end
    PopupViewController:call("addPopupView", view)
end

-- 更新剩余时间
function HeroGatherView:updateStamp()
	local _stamp = getTimeStamp()
    local _time =  self.ctrl.m_time - _stamp
    if _time >= 0 then
        self.ui.m_lbTalk1:setString(getLang("683869",format_time(_time)))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            self.v_scheduleId = nil
            self:rewardView()
        end
    end
end

function HeroGatherView:rewardView()
    self.ui.m_lbnode1:setVisible(false)
    self.ui.m_TopDesc:setVisible(false)
    self.ui.m_getBtn:setEnabled(true)
    self.ui.m_lbBtn:setString(getLang("683865"))
end

return HeroGatherView