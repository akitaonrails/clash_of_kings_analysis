local HeroSkillUpgradeView =
    class(
    "HeroSkillUpgradeView",
    function()
        return PopupBaseView:create()
    end
)
HeroSkillUpgradeView.__index = HeroSkillUpgradeView




function HeroSkillUpgradeView:create(skillInfo, father)
    local view = HeroSkillUpgradeView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"HeroSkillUpgradeView.ccbi", 0,nil,true,{
		"onClickUpgrade", "onGetItemClick1", "onGetItemClick2"}
	)
    if view:initView(skillInfo, father) == false then
        return nil
    end
    return view
end

function HeroSkillUpgradeView:initView(skillInfo, father)
    self.skillInfo = skillInfo
    self.father = father
    self.isPlayAction =  false 
    self.heroPowerControl = require('game.hero.HeroPowerController'):getInstance()
  --  registerTouchHandler(self)
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

    self.ui.m_picNode:removeAllChildren()
    
      local frameName = CCCommonUtilsForLua:getPropById(self.skillInfo.id,"frame")
    if not string.isNilOrEmpty(frameName) then
        local frame = frameName ..".png"
        local frameSpr = CCLoadSprite:createSprite(frame)
        self.ui.m_picNode:addChild(frameSpr)
    end
    
	local picstr = skillInfo:getIconStr()
	local spr = CCLoadSprite:call("createSprite", picstr)
	self.ui.m_picNode:addChild(spr)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)

	self.ui.m_titleName:setString(getLang("169836"))
    self.ui.m_levelSignLbl:setString(getLang("108634"))
    self.ui.m_PropSignLbl:setString(getLang("5600168"))
    self.ui.m_arrow1:setString("->")
    self.ui.m_arrow2:setString("->")
    self.ui.m_middle1:setString("/")
    self.ui.m_middle2:setString("/")
  
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, getLang("10010063"))

    local HeroStarSkillTreeCtl = require("game.hero.NewUI_v2.HeroStarSkillTreeCtl"):getInstance()
    self.oldLv = HeroStarSkillTreeCtl:getSkillLv(self.heroId,skillInfo.id)--self.skillInfo:getLevel()
    self.oldPower = 0
    if self.heroPowerControl:isOpenNewHeroView() then
        self.oldPower = self.heroPowerControl:getHeroOneSkillPower(self.skillInfo.id, self.oldLv)
    end
    
    self.ui.m_selectSpr1:setVisible(false)
    self.ui.m_selectSpr2:setVisible(false)
    self.m_curSelecIndex = nil
    self:refreshView()
    self:initCResponseHandler()
    return true
end

function HeroSkillUpgradeView:updateSucc()
    self:refreshView()
    if self.heroPowerControl:isOpenNewHeroView() then
        local newLv = self.skillInfo:getLevel()
        if newLv > self.oldLv then
            self.oldLv = newLv
            local newPower = self.heroPowerControl:getHeroOneSkillPower(self.skillInfo.id, newLv)
            local subPower = newPower - self.oldPower
            if subPower > 0 then
                self:showPowerAni(subPower)
            end
            self.oldPower = newPower
        end
    end
end

function HeroSkillUpgradeView:refreshView()
    self.ui["m_needNode1"]:setVisible(false)
    self.ui["m_needNode2"]:setVisible(false)
    local skillInfo = self.skillInfo
    local father = self.father
    local curLevel = skillInfo:getLevel()
    local maxLevel = skillInfo:getMaxLevel()

    local tail =skillInfo:getTail()
    local desc = skillInfo:getPreDescription()
    local curValue = skillInfo:getValueByLevel(curLevel)..tail

    self.ui.m_lvLabel:setString(tostring(curLevel))
    self.ui.m_curLvLabel:setString("Lv."..tostring(curLevel))
    self.ui.m_curPropLbl:setString(curValue)
    if curLevel < maxLevel then
        self.ui.m_nextLvLbl:setString("Lv."..tostring(curLevel+1))
        self.ui.m_nextPropLbl:setString(skillInfo:getValueByLevel(curLevel+1)..tail)

        local itemTbl, numTbl = skillInfo:getUpCostIdAndNumByLevel(curLevel)
        local index = 1
        local itemListTbl = {}
        for i, item in pairs(itemTbl) do
            if item ~= "" and numTbl[i] and numTbl[i] ~= "" then
                itemListTbl[index] = {
                    itemId = math.tonumber(item),
                    needNum = math.tonumber(numTbl[i]),
                }
                index = index + 1
            end
        end
        self.m_itemList = itemListTbl
        
        for i = 1, 2 do
            if itemListTbl[i] then
                self.ui["m_needNode"..i]:setVisible(true)
                self:setItemInfo(itemListTbl[i], i)
            else
                self.ui["m_needNode"..i]:setVisible(false)
            end
        end
        if self.m_curSelecIndex == nil then
            self:setSelectIndex(1)
        end
        self.ui.m_upgradeBtn:setEnabled(true)
        self.ui.m_upgradeBtn:setVisible(true)

    else
        local value = getLang("52237478")
        self.ui.m_nextLvLbl:setString(value)
        self.ui.m_nextPropLbl:setString(value)
        self.ui.m_upgradeBtn:setEnabled(false)
         self.ui.m_upgradeBtn:setVisible(false)
    end

    if self.isPlayAction then 
        CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_nextLvLbl,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_nextLvLbl))
        CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_nextPropLbl,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_nextPropLbl))
        self.isPlayAction = false
    end 

    local str1 = nil
    local pos = string.find(desc, '{0}')
    local nowLabel1 = desc
    local nowLabel2 = skillInfo:getAddDescriptionByLevel(skillInfo:getLevel())

    local ret = ''
    local lastTime = CCCommonUtilsForLua:call("getPropById", skillInfo.id, "description1_duration")
    if lastTime ~= "" then
        ret = ret .. getLang("5502544", lastTime)
    end

    -- 5502545    ,冷却时间{0}小时
    local cd_time = self:getCDTime(skillInfo.id, heroInfo)
    cd_time = cd_time / (60 * 60)
    local roundcdtime = math.floor(cd_time)
    if roundcdtime - cd_time == 0 then
        cd_time = tostring(cd_time)
    else
        cd_time = string.format("%.1f", cd_time)
    end
    if tonumber(cd_time) > 0 then
        ret = ret .. getLang("5502545", cd_time)
    end

    local str1 = nil
    local pos = string.find(nowLabel1, '{0}')
    if pos then
        str1 = string.join("", getLang("105455"), " ", string.sub(nowLabel1, 1, pos-1), nowLabel2)
       local length = string.len(nowLabel1)
        if pos+3 < length then
            str1 = string.join("", str1, string.sub(nowLabel1, pos+3, length), ret)
        else
            str1 = str1 .. ret
        end
    else
        str1 = string.join("", getLang("105455"), " ", nowLabel1, nowLabel2, ret)
    end
    self.ui.m_skillDesc:setString(str1)

end

function HeroSkillUpgradeView:setItemInfo(info, index)
    local tinfo = ToolController:call("getToolInfoForLua", info.itemId)
    if nil ~= tinfo then
        local costIconStr = CCCommonUtilsForLua:call("getPropById", tostring(info.itemId), "icon") .. ".png"
        local sf = CCLoadSprite:call("getSF", costIconStr)
        local iconSpr = self.ui["m_itemIconSp"..index]
        iconSpr:setSpriteFrame(sf)
        CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 50, true)
        
        local curNum = tinfo:call("getCNT")
        info.curNum = curNum
        local curNumLbl = self.ui["m_curNumLbl"..index]
        curNumLbl:setString(CC_ITOA_2K(curNum))
        self.ui["m_needCountLbl"..index]:setString(CC_CMDITOA(info.needNum))
        if curNum < info.needNum then
            -- 显示红色
            curNumLbl:setColor(cc.c3b(239, 12, 0))
        else
            -- 显示白色
            curNumLbl:setColor(cc.c3b(255, 255, 255))
            if self.m_curSelecIndex == nil then
                self:setSelectIndex(index)
            end
        end
    end
     
   


      self.upgrading = false 
end

function HeroSkillUpgradeView:onCleanup()
end
function HeroSkillUpgradeView:onPaySuccess()
      self:refreshView()
end

function HeroSkillUpgradeView:onEnter()
    registerScriptObserver(self, self.updateSucc, "hero_info_back_upskill")
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():add(self.onPaySuccess,self)
    self:onCResponseFunction("onEnter")
end

function HeroSkillUpgradeView:onExit()
    unregisterScriptObserver(self, "hero_info_back_upskill")
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():remove(self.onPaySuccess,self)
     self:onCResponseFunction("onExit")
end

function HeroSkillUpgradeView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_nodeBg, x, y) then
        self.touchType = 0
        return true
    elseif touchInside(self.ui.m_touchSelectNode1, x, y) then
        self.touchType = 1
        return true
    elseif touchInside(self.ui.m_touchSelectNode2, x, y) then
        self.touchType = 3
        return true
    elseif self.ui.m_upgradeBtn:isEnabled() and touchInside(self.ui.m_upgradeBtn, x, y) then
         self:onCResponseFunction("openCResponseHandler")
          return true
    end

    return false
end

function HeroSkillUpgradeView:onTouchMoved(x, y)
end

function HeroSkillUpgradeView:onTouchEnded(x, y)
    if self.touchType == 0 and not touchInside(self.ui.m_nodeBg, x, y) then
        self:call("closeSelf")
    elseif self.touchType == 1 
        and self.ui.m_needNode1:isVisible() 
        and touchInside(self.ui.m_touchSelectNode1, x, y) then
        self:setSelectIndex(1)
    elseif self.touchType == 3
        and self.ui.m_needNode2:isVisible() 
        and touchInside(self.ui.m_touchSelectNode2, x, y) then
        self:setSelectIndex(2)
    end

     self:onCResponseFunction("closeCResponseHandler")
end

function HeroSkillUpgradeView:setSelectIndex(index)
    if self.m_curSelecIndex ~= index then
        if self.m_curSelecIndex then
            self.ui["m_selectSpr"..self.m_curSelecIndex]:setVisible(false)
        end
    end
    self.m_curSelecIndex = index
    self.ui["m_selectSpr"..index]:setVisible(true)
end

function HeroSkillUpgradeView:onClickUpgrade()
    local info = self.m_itemList[self.m_curSelecIndex]
    if info == nil then
        return
    end
    
    if  self:onCResponseFunction("getLongPressState") then 
        return
    end 

    if info.curNum < info.needNum then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164457"))
        return
    end

    self.ui.m_upgradeBtn:setEnabled(false)
    self.upgrading = true
    self.isPlayAction = true
    self:onCResponseFunction("refreshClickNum")
    HeroManager.startUpBaseSkill(self.skillInfo.id, info.itemId)
end


function HeroSkillUpgradeView:onGetItemClick1()
    local itemId = self.m_itemList[1].itemId
    -- 跳转
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId, self.father.heroId))
end

function HeroSkillUpgradeView:onGetItemClick2()
    local itemId = self.m_itemList[2].itemId
    -- 跳转
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId, self.father.heroId))
end
   
function HeroSkillUpgradeView:getCDTime( skillId, heroInfo  )
	local cd_time = math.tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "cd_time"))
	cd_time = cd_time * 60
	-- 增加作用号的作用
	local effId = math.tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "cdtime_effect"))
	if effId == 0 then
		return cd_time
	end

	if nil == heroInfo then
		return cd_time
	end

	local value = heroInfo:getStaticEffValueOnEquipAndSuit(effId)
	cd_time = cd_time * (1 - value / 100)
	cd_time = math.max(cd_time, 0)
	cd_time = math.floor(cd_time)
	-- MyPrint("str1 cd_time2 ", cd_time)
	return cd_time
end

function HeroSkillUpgradeView:initCResponseHandler()
     
	if not  CCCommonUtilsForLua:isFunOpenByKey("long_press_operation_2") then 
		return
	end 
	local params = {}
	params.continuou_data = {}
	params.longPress_data = {}
	params.moduleType = 7
    params.continuou_data.viewCount = 2
	local callBack = function()
        
		if self.upgrading then 
			return 
		end 

        if not tolua.isnull(self) then 
             
            
           local info = self.m_itemList[self.m_curSelecIndex]

            if info and info.curNum > info.needNum then
            -- 判断道具

                self.upgrading = true
                self.isPlayAction = true
                HeroManager.startUpBaseSkill(self.skillInfo.id, info.itemId)
                self.mCResponse:refreshRequestNum()
            else 
                self.mCResponse.m_touchIdx = 0
            end
       

        end 
        
	end 
    
    params.continuou_data.time = 2
	params.longPress_data.requestCallback = callBack
	params.clickBtn = self.ui.m_upgradeBtn
	params.obj = self
	self.mCResponse = Drequire("game.activity.ContinuousResponse.CResponseHandler"):create(params)
    
end 

function HeroSkillUpgradeView:onCResponseFunction(name)

	if  self.mCResponse  then
		if self.mCResponse[name] then 
	      return self.mCResponse[name](self.mCResponse)
		end 
	end 

    return false
end 

function HeroSkillUpgradeView:showPowerAni(powerNum)
    self.ui.m_lbAddPower:setString("+"..CC_CMDITOA(powerNum))
    self.ui.m_powerAniNode:setVisible(true)
	
    self:addAni(self.ui.m_powerAni,"king_biography_powerup",false,true,function()
        self.ui.m_powerAniNode:setVisible(false)
    end)
end

function HeroSkillUpgradeView:addAni(node,name,loop,isRemove,cbfun)
    if isRemove then
        node:removeAllChildren()
    end
    local aniObj = AvatarController:getInstance():createNodeByAvatarConfig(name, 0, 0, loop)
    if aniObj and aniObj.animationObj then
        node:addChild(aniObj)
        local function CallBack(event)
            node:removeChild(aniObj)
            if cbfun then cbfun() end
        end
        aniObj.animationObj:registerSpineEventHandler(CallBack,spEventType.SP_ANIMATION_COMPLETE)
    end
end

return HeroSkillUpgradeView
