--官职技能树状 升级解锁面板
local superClass = Drequire("game.hero.HeroSkillUpgradeView")
local HeroStarSkillTreeUp = class("HeroStarSkillTreeUp",superClass)

local HeroStarSkillTreeCtl = require("game.hero.NewUI_v2.HeroStarSkillTreeCtl"):getInstance()
function HeroStarSkillTreeUp:create(skillInfo,heroId)
    local view = HeroStarSkillTreeUp.new()
	utils.getExtendClass( "Template_ui" ):create(view,"HeroSkillUpgradeView.ccbi", 0,nil,true,{
		"onClickUpgrade", "onGetItemClick1", "onGetItemClick2"}
	)
    if view:initView(skillInfo, heroId) == false then
        return nil
    end
    return view
end

function HeroStarSkillTreeUp:initView(skillInfo, heroId)
    self.heroId = heroId
    self.isPlayAction = false 
    self.m_skillCondition = true 
    self.m_heroCondition = true
    
    self.m_skillCondition = HeroStarSkillTreeCtl:isSkillCanUnlock(heroId,skillInfo.id)
    self.m_heroCondition =  HeroManager.isTalentSatisfiedAwakenLevel(skillInfo.id,heroId)
    self.condition_awaken_level =  tonumber(CCCommonUtilsForLua:getPropByIdGroup("general_skill", skillInfo.id, "condition_awaken_level")) or 0 
    
    self.skillCanUnlock = self.m_skillCondition and self.m_heroCondition
    
    self.super.initView(self,skillInfo, {heroId = heroId})
    
    self.ui.m_titleName:setString(skillInfo:getName())
   
    return true
end

function HeroStarSkillTreeUp:createSkillDesScrollView()
    local bgSize = self.ui.m_scrollParent:getContentSize()

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(bgSize)
    scrollView:setContentSize(bgSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_scrollParent:addChild(scrollView)
    self.m_desScrollView = scrollView

    self.ui.m_skillDesc:retain()
    self.ui.m_skillDesc:removeFromParent()
    scrollView:addChild(self.ui.m_skillDesc)
    self.ui.m_skillDesc:release()
    self.ui.m_maxValue:retain()
    self.ui.m_maxValue:removeFromParent()
    scrollView:addChild(self.ui.m_maxValue)
    self.ui.m_maxValue:release()
end

function HeroStarSkillTreeUp:refreshSkillDesScrollView()
    local bgSize = self.ui.m_scrollParent:getContentSize()
    local lbSize = self.ui.m_skillDesc:getContentSize()
    local lbSize2 = self.ui.m_maxValue:getContentSize()
    local height = lbSize.height + lbSize2.height + 5
    self.m_desScrollView:setContentSize(cc.size(bgSize.width, height))
    bgSize = self.m_desScrollView:getContentSize()
    self.ui.m_skillDesc:setAnchorPoint(cc.p(0,1))
    self.ui.m_skillDesc:setPosition(cc.p(bgSize.width/2 - lbSize.width/2, bgSize.height))
    self.ui.m_maxValue:setAnchorPoint(cc.p(0.5,1))
    self.ui.m_maxValue:setPosition(cc.p(bgSize.width/2, bgSize.height - lbSize.height - 5))
    self.m_desScrollView:setContentOffset(self.m_desScrollView:minContainerOffset())
end

function HeroStarSkillTreeUp:refreshView()
    if not self.m_desScrollView then
        self:createSkillDesScrollView()
    end

    self.ui["m_needNode1"]:setVisible(false)
    self.ui["m_needNode2"]:setVisible(false)
    local heroList = HeroManager.getHeroInfo()
    local heroInfo = heroList[self.heroId]
    self.ui.m_upgradeBtn:setVisible(heroInfo and heroInfo.obtain)
    local skillInfo = self.skillInfo
  
    local curLevel = HeroStarSkillTreeCtl:getSkillLv(self.heroId,skillInfo.id)
    local maxLevel = skillInfo:getMaxLevel()
    self.ui.m_lvLabel:setString(tostring(curLevel))

    local tail =skillInfo:getTail()
    local curValue = skillInfo:getValueByLevel(curLevel)..tail
    self.ui.m_curLvLabel:setString("Lv."..tostring(curLevel))
    self.ui.m_curPropLbl:setString(curValue)
    --技能当前效果描述--------------------------
    local descDialog = CCCommonUtilsForLua:call("getPropById", skillInfo.id, "description1")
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

    local descValue = skillInfo:getAddDescriptionByLevel(skillInfo:getLevel())
    local maxValue =   skillInfo:getValueByLevel(maxLevel)..tail
    local desc = getLang("52248159")..": " ..getLang(descDialog,descValue)..ret
    self.ui.m_skillDesc:setString(desc)
    self.ui.m_maxValue:setString(getLang("683891",maxValue))
    self.ui.m_maxValue:setPositionY(self.ui.m_skillDesc:getPositionY() - self.ui.m_skillDesc:getContentSize().height/2-10) 
    --是否解锁

    self:refreshSkillDesScrollView()
   
    self.curLevel = curLevel
    self.ui.m_nextLvLbl:setString("Lv."..tostring(curLevel+1))
    self.ui.m_nextPropLbl:setString(skillInfo:getValueByLevel(curLevel+1)..tail)
    local text = curLevel == 0 and "102113" or "10010063"
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, getLang(text))
    self.m_itemList = {}

       self.ui.m_lb2:setVisible(false)
    if curLevel == 0 then
        --没解锁
        
        local skillCanUnlock = self.skillCanUnlock
       
        self.ui.m_needNode1:setVisible(skillCanUnlock)
        self.ui.m_needNode2:setVisible(skillCanUnlock)
        self.ui.m_nodeUnlockIcon:setVisible(not skillCanUnlock)
        self.ui.m_upgradeBtn:setVisible(heroInfo and heroInfo.obtain and skillCanUnlock)
      
        if not skillCanUnlock then
            HeroStarSkillTreeCtl:setConditionIcon(self.ui.m_nodeUnlockIcon,self.heroId,skillInfo.id ,self.m_skillCondition)


            local str = getLang("683487")
            if  self.condition_awaken_level == 1  then
                str = getLang("683488")
            elseif self.condition_awaken_level == 2 then
                str = getLang("683489")
            end 
            self.ui.m_lb2:setString(str)


            self.ui.m_lb2:setVisible(not self.m_heroCondition)
        else
            local unlockCostStr = CCCommonUtilsForLua:call("getPropById", tostring(skillInfo.id), "sub_skill_unlock_item")
            local temp = string.splitNSep(unlockCostStr,"|;")
            for i = 1, 2 do
                local item = temp[i]
                self.ui["m_needNode"..i]:setVisible(item ~= nil)
                if item then
                    table.insert(self.m_itemList,{itemId = tonumber(item[1]),needNum = tonumber(item[2])})
                    self:setItemInfo(self.m_itemList[i], i)

                end
               
            end
        end
        return
    end

    if curLevel < maxLevel then
       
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
end 
function HeroStarSkillTreeUp:onClickUpgrade()
    local info = self.m_itemList[self.m_curSelecIndex]
    if info == nil then
        return
    end

    if getToolCount(info.itemId) < info.needNum then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164457"))
        return
    end

    self.ui.m_upgradeBtn:setEnabled(false)
    if self.curLevel == 0 and self.skillCanUnlock then
        --解锁
        HeroStarSkillTreeCtl:reqUnlockBaseSkill( self.skillInfo.id,info.itemId)
    else
        HeroManager.startUpBaseSkill(self.skillInfo.id, info.itemId)
    end
    self.isPlayAction = true 
end

function HeroStarSkillTreeUp:onClickUnlock()
    if getToolCount(self.itemId) <  self.num then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
        if view then
            PopupViewController:addPopupView(view)
        else
            LuaController:flyHint("", "", getLang("102198"))--102198=道具不足
        end
        return
    end
    self.ui.m_btnUnlock:setVisible(false)
    HeroStarSkillTreeCtl:reqUnlockBaseSkill( self.skillInfo.id,self.itemId)
end


return HeroStarSkillTreeUp
