local Level_config = {
    min = 15,
    max = 18,
}

-- local FUN_BUILD_BARRACK1 = 423000010	--兵营
-- local FUN_BUILD_BARRACK2 = 424000011	--马厩
-- local FUN_BUILD_BARRACK3 = 425000013	--靶场
-- local FUN_BUILD_BARRACK4 = 426000008	--战车
local BuildKey = {FUN_BUILD_BARRACK1, FUN_BUILD_BARRACK2, FUN_BUILD_BARRACK3, FUN_BUILD_BARRACK4}

local SkillCellSize = cc.size(150, 155)

local SoldierTrainingView = class('SoldierTraining', PopupBaseView)

function SoldierTrainingView:create(buildType,buildKey)
    CCLoadSprite:call("loadDynamicResourceByName", "SoldierTraining_face")
    local view = SoldierTrainingView.new()
    Drequire("game.SoldierTraining.SoldierTrainingView_ui"):create(view, 1)
    if view:initView(buildType,buildKey) then
        return view
    end
end

function SoldierTrainingView:initView(buildType, buildKey)
    self.m_buildType = buildType
    self.m_buildKey = buildKey
    self.m_isShowPowerList = false
    self.m_skillIndex = 1
    self.m_ctrl = Drequire("game.SoldierTraining.SoldierTrainingController").getInstance() 
    self.m_ctrl:setView(self)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, self:getTabTitle(0))	
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, self:getTabTitle(1))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab3, self:getTabTitle(2))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab4, self:getTabTitle(3))	

    self:createTableView()
    registerTouchHandler(self)

    if self.m_ctrl:isHaveData() then
        self:onClickTab(buildKey, self:getBuildTypeIndex(buildType))
    else
        self.m_ctrl:reqData()
    end
    return true
end

function SoldierTrainingView:onEnter( )
    registerScriptObserver(self, self.onGetData, "SoldierTrainingView_getData_callback")
    registerScriptObserver(self, self.onUnlock, "SoldierTrainingView_getUnlock_callback")
    registerScriptObserver(self, self.onSoldierLevelUp, "SoldierTrainingView_getSoldierLevelUp_callback")
    registerScriptObserver(self, self.onSkillLevelUp, "SoldierTrainingView_getSkillLevelUp_callback")
    registerScriptObserver(self, self.showMaskButtom, "SoldierTrainingView_showMaskButtom")
end

function SoldierTrainingView:onExit( )
    unregisterScriptObserver(self, "SoldierTrainingView_getData_callback")
    unregisterScriptObserver(self, "SoldierTrainingView_getUnlock_callback")
    unregisterScriptObserver(self, "SoldierTrainingView_getSoldierLevelUp_callback")
    unregisterScriptObserver(self, "SoldierTrainingView_getSkillLevelUp_callback")
    unregisterScriptObserver(self, "SoldierTrainingView_showMaskButtom")
end

function SoldierTrainingView:onCleanup()
    self.m_ctrl:setView(nil)
    self.m_ctrl:purge()
end

--- 网路逻辑 ---------------------------------------------------

function SoldierTrainingView:onGetData()
    self:onClickTab(self.m_buildKey, self:getBuildTypeIndex(self.m_buildType))
end

function SoldierTrainingView:onUnlock()
    self:refreshLevelbtn(self.m_currentData)
    self:refreshButtom("skill", self.m_currentData)
    self.ui.m_tableView:setVisible(false)
    self:showUnlock()
    self.ui.m_btnMaskAll:setVisible(true)
end

function SoldierTrainingView:onSoldierLevelUp()
    self:refreshButtom("soldier", self.m_currentData)
end

function SoldierTrainingView:onSkillLevelUp(obj)
    local intObj = tolua.cast(obj, "CCInteger")
    local index = intObj:getValue()
    self:refreshLevelbtn(self.m_currentData)
    self:refreshButtom("skill", self.m_currentData)
    self:showLevelUp(index)
    CCSafeNotificationCenter:postNotification("SoldierTrainingSkillCell_onShowLevelUp", CCInteger:create(index))
end

function SoldierTrainingView:showMaskButtom(obj)
    local bObj = tolua.cast(obj, "CCBool")
    self.ui.m_btnMaskAll:setVisible(bObj:getValue())
end

--- 滑动逻辑 ---------------------------------------------------

function SoldierTrainingView:createTableView()
	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_nodeListParent:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
    self.ui.m_nodeListParent:addChild(scrollView)
    self.m_scrollView = scrollView
    local function scrollViewDidScroll()
        self:soldierScrollViewDidScroll(scrollView)
    end
    scrollView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
    scrollView:setDelegate()

    local cell = Drequire("game.SoldierTraining.SoldierTrainingViewCell"):create() 
	self.m_scrollView:addChild(cell)
    self.m_curCell = cell
end

function SoldierTrainingView:soldierScrollViewDidScroll(view)
    local contentOffset = view:getContentOffset()
    if math.abs(contentOffset.x) > 50 and self.m_touchOver then
        if contentOffset.x < 0 then
            self:moveLeft()
        else
            self:moveRight()
        end
        view:setContentOffset(cc.p(0, 0))
        self:refreshCell(self.m_curData)
    end
end

function SoldierTrainingView:moveLeft()
    self.m_curData.index = (self.m_curData.index - 2 + #self.m_curData.curArmyIds) % #self.m_curData.curArmyIds + 1
end

function SoldierTrainingView:moveRight()
    self.m_curData.index = self.m_curData.index % #self.m_curData.curArmyIds + 1
end

function SoldierTrainingView:onTouchBegan(x, y)
    self.m_touchOver = false
    return true
end

function SoldierTrainingView:onTouchMoved(x, y)
end

function SoldierTrainingView:onTouchEnded(x, y)
    self.m_touchOver = true
end

function SoldierTrainingView:onLeftBtnClick()
    if not self.m_curData or not self.m_curData.curArmyIds then
        return
    end
    self:moveLeft()
    self:refreshCell(self.m_curData)
end

function SoldierTrainingView:onRightBtnClick()
    if not self.m_curData or not self.m_curData.curArmyIds then
        return
    end
    self:moveRight()
    self:refreshCell(self.m_curData)
end

--- 页签 ---------------------------------------------------

function SoldierTrainingView:onClickTab(buildKey, index)
    if self.m_tabIndex ~= index then
		self.m_tabIndex = index
		self:refreshTab(buildKey, index)
	end
end

function SoldierTrainingView:getTabTitle( tabIndex )
	if tabIndex==0 then
		return getLang("151440")	--151440=步兵
	elseif tabIndex==1 then
		return getLang("151441")	--151441=骑兵
	elseif tabIndex==2 then
		return getLang("151442")	--151442=弓兵
	elseif tabIndex==3 then
		return getLang("151443")	--151443=车兵
	end
end

function SoldierTrainingView:getBuildTypeIndex( buildKey )
	if buildKey==BuildKey[1] then
		return 0
	elseif buildKey==BuildKey[2] then
		return 1
	elseif buildKey==BuildKey[3] then
		return 2
	elseif buildKey==BuildKey[4] then
		return 3
	end
end

function SoldierTrainingView:onClickTab1(  )
    local key = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_BARRACK1)
    self:onClickTab(key, self:getBuildTypeIndex(FUN_BUILD_BARRACK1))
end

function SoldierTrainingView:onClickTab2(  )
    local key = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_BARRACK2)
    self:onClickTab(key, self:getBuildTypeIndex(FUN_BUILD_BARRACK2))
end

function SoldierTrainingView:onClickTab3(  )
    local key = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_BARRACK3)
    self:onClickTab(key, self:getBuildTypeIndex(FUN_BUILD_BARRACK3))
end
	
function SoldierTrainingView:onClickTab4(  )
    local key = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_BARRACK4)
    self:onClickTab(key, self:getBuildTypeIndex(FUN_BUILD_BARRACK4))
end

function SoldierTrainingView:onClickBottomTab(index, isRefresh)
    if self.m_bottomTabIndex ~= index or isRefresh then
		self.m_bottomTabIndex = index
		self:refreshBottomTab(index)
	end
end

function SoldierTrainingView:onClickSoldier( )
    self:onClickBottomTab(0)
end

function SoldierTrainingView:onClickSkill(  )
    self:onClickBottomTab(1)
end

function SoldierTrainingView:onClickTopSkill(  )
    self:onClickBottomTab(1)
end

--- 刷新界面 ---------------------------------------------------

function SoldierTrainingView:refreshBottomTab(index)
    if not self.m_currentData then
        return
    end

	self.ui.m_btnSoldier:setEnabled(index~=0)
	self.ui.m_btnSkill:setEnabled(index~=1)
    self.ui.m_nodeSoldierOn:setVisible(index~=1)
    self.ui.m_nodeSkillOn:setVisible(index~=0)

    self.m_skillIndex = 1

    self:refreshButtom(index == 0 and "soldier" or "skill", self.m_currentData)
end

function SoldierTrainingView:refreshTab(buildKey, index)
	self.ui.m_btnTab1:setEnabled(index~=0)
	self.ui.m_btnTab2:setEnabled(index~=1)
	self.ui.m_btnTab3:setEnabled(index~=2)
	self.ui.m_btnTab4:setEnabled(index~=3)

    self.m_curData = {
        index = 1,
        curArmyIds = self:refreshListData(buildKey)
    }
    if not self.m_curData.curArmyIds then
        return
    end
    self:refreshCell(self.m_curData)
end

function SoldierTrainingView:refreshCell(data)
    local info = GlobalData:call("getArmyInfoById", data.curArmyIds[data.index])
    if not info then
        self.m_currentData = nil
        return
    end
    self.m_curCell:refreshCell(info, data.index)
    local id = info:getProperty("armyId")
    self.m_currentData = self.m_ctrl:getDataById(id)
    self.m_currentData.info = info

    self:refreshLevelbtn(self.m_currentData)
    self:onClickBottomTab(0, true)
end

function SoldierTrainingView:refreshButtom(type, data)
    local tempData = nil
    if type == "soldier" then
        local config = self.m_ctrl:getSoldierData(data.id, data.level)
        tempData = {
            name = data.info:call("getName"),
            level = data.level,
            item = config.item,
            itemNum = config.itemNum,
        }
        self.ui.m_lblPower:setString(config.power)
        self.ui.m_nodeSkillList:setVisible(false)
    elseif type == "skill" then
        if data.isLock then
            local config = self.m_ctrl:getSkillUnlockData(data.id)
            tempData = {
                hint = getLang("102113"),
                item = config.item,
                itemNum = config.itemNum,
            }
            self.ui.m_nodeSkillList:setVisible(false)
        else
            self.ui.m_nodeSkillList:setVisible(true)
            self:resetSkillList(data.skill)
            local skill = data.skill[self.m_skillIndex]
            local config = self.m_ctrl:getSkillData(skill.id)
            local attrData = self.m_ctrl:getSkillTypeAllData(skill.id)
            local level1, level2 = self.m_ctrl:getSkillLevelSize(skill.level)
            tempData = {
                item = config.item,
                itemNum = config.itemNum,
                name = getLang(config.name),
                level = level1,
                -- hint = getLang(config.dialog),
                effectName = getLang(config.dialog),
                leftVlaue = skill.level > 0 and DataController.LuaEffectController:getEffectFormatStr(attrData[skill.level].effect, attrData[skill.level].effectValue) or "0",
                rightVlaue = DataController.LuaEffectController:getEffectFormatStr(attrData[skill.level+1].effect, attrData[skill.level+1].effectValue)
            }
        end
    end
    self.ui.m_btnSkillAttr:setVisible(type == "skill")
    self:refreshBottomUI(tempData)
end

function SoldierTrainingView:refreshListData(buildKey)
    if not self.m_allArmyIds then
        self.m_allArmyIds = {}
    end
    local armyIds = nil
    if not self.m_allArmyIds[buildKey] then
        self.m_allArmyIds[buildKey] = {}
        local buildInfo = FunBuildController:call("getFunbuildForLua", buildKey)
        local open_arms = buildInfo:getProperty("open_arms")
        local armyIdsTemp = ArmyController:call("getInstance"):call("getCreateSoldierIds", open_arms, false)
        armyIds = {}
        for _, v in ipairs(armyIdsTemp) do
            local lvRank = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", v, "level")) or 0
            if lvRank >= Level_config.min and lvRank <= Level_config.max then
                table.insert(armyIds, v)
            end
        end
        self:sortTmpArrayByLv(armyIds, true)
        self.m_allArmyIds[buildKey] = armyIds
    end
    armyIds = self.m_allArmyIds[buildKey]
    return armyIds
end

function SoldierTrainingView:sortTmpArrayByLv(arr, m_lvOrderSet)
    local compare = function (armgId1, armgId2)
        local lvRank1 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId1, "level_rank")) or 0
        local lvRank2 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId2, "level_rank")) or 0
        -- true代表升序 false降序
        if m_lvOrderSet then
            return lvRank1 < lvRank2
        else 
            return lvRank2 < lvRank1
        end
    end
    
    table.sort(arr, compare)
end

function SoldierTrainingView:refreshBottomUI(data)
    if data.name then
        self.ui.m_nodeNameParent:setVisible(true)
        self.ui.m_lbBottomName:setString(data.name)
        self.ui.m_lbBottomLevel:setString("Lv." .. data.level)
        local x = self.ui.m_lbBottomName:getPositionX()
        local width = self.ui.m_lbBottomName:getContentSize().width
        self.ui.m_nodeLevel:setPositionX(x - width/2 - 60)
    else
        self.ui.m_nodeNameParent:setVisible(false)
    end
    if data.hint then
        self.ui.m_lbBottomHint:setString(data.hint)
    else
        self.ui.m_lbBottomHint:setString("")
    end
    self.ui.m_nodeEffect:setVisible(false)
    if data.leftVlaue then
        self.ui.m_nodeEffect:setVisible(true)
        self.ui.m_lbEffectName:setString(data.effectName)
        self.ui.m_lbEffectLeft:setString(data.leftVlaue)
        self.ui.m_lbEffectRight:setString(data.rightVlaue)
    end

    local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(data.item))
    if toolInfo then
        local itemData = {
            type = 0,
            itemId = data.item,
        }
        LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeIcon, 40, nil, nil, nil, true)
        local ownNum = toolInfo:call("getCNT")
        local numStr = ownNum..'/'..tostring(data.itemNum)
        self.ui.m_costLabel:setString(numStr)
        if ownNum < tonumber(data.itemNum) then
            self.ui.m_costLabel:setColor(cc.c3b(245,20,20))
        else
            self.ui.m_costLabel:setColor(cc.c3b(182,158,119))
        end
        x = self.ui.m_costLabel:getPositionX()
        width = self.ui.m_costLabel:getContentSize().width
        self.ui.m_nodeIcon:setPositionX(x - width/2 - 30)

        self.ui.m_btnGo:setEnabled(ownNum >= tonumber(data.itemNum))
    end
end

function SoldierTrainingView:refreshLevelbtn(data)
    if data.isLock then
        self.ui.m_spLock:setVisible(true)
        self.ui.m_nodeSkillLevel:setVisible(false)
    else
        self.ui.m_spLock:setVisible(false)
        self.ui.m_nodeSkillLevel:setVisible(true)
        local level = 0
        for index, value in ipairs(data.skill) do
            level = level + self.m_ctrl:getSkillLevelSize(value.level)
        end
        self.ui.m_lbSkillLevel:setString("Lv." .. level)
    end
    local configData = self.m_ctrl:getArmySkillDataById(data.id)
    if not configData then   
        return
    end
    local iconFrame = CCLoadSprite:call("getSF", string.format("%s.png", configData.config.skill_pic or ""))
    if iconFrame then
        self.ui.m_spSkillIcon:setSpriteFrame(iconFrame)
    end
end

function SoldierTrainingView:resetSkillList(array)
    local width = #array * SkillCellSize.width
    self.ui.m_tableView:setViewSize(cc.size(width, SkillCellSize.height))
    local size = self.ui.m_btnMask:getContentSize()
    self.ui.m_tableView:setTouchEnabled(width > size.width)
    self.ui.m_tableView:setPositionX(size.width/2 - width/2)
    self.ui:setTableViewDataSource("m_tableView", array)
end

function SoldierTrainingView:setSkillIndex(index)
    self.m_skillIndex = index
    CCSafeNotificationCenter:postNotification("SoldierTrainingView_refreshSelect")
    self:refreshButtom("skill", self.m_currentData)
end

--- 属性列表 ---------------------------------------------------

function SoldierTrainingView:setAttributeList(data)
    local layer = cc.Layer:create()
    layer:setAnchorPoint(cc.p(0,0))

    self.ui.m_nodeAttribute:removeAllChildren()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_nodeAttribute:getContentSize())
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    scrollView:ignoreAnchorPointForPosition(false)
    scrollView:setAnchorPoint(ccp(0, 0))
    scrollView:setPosition(cc.p(0, 0))
    self.ui.m_nodeAttribute:addChild(scrollView)
    scrollView:addChild(layer)

    local config = self.m_ctrl:getSoldierData(data.id, data.level)

    local cellHeight = 40
    local height = 0
    for index=#config.effect,1,-1 do
        local layerBg = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xingxi-toumingdu45%.png")
        layerBg:setAnchorPoint(cc.p(0, 0))
        layerBg:setOpacity(115)
        layerBg:ignoreAnchorPointForPosition(false)
        layerBg:setPreferredSize(cc.size(self.ui.m_nodeAttribute:getContentSize().width, cellHeight))
        layerBg:setPosition(cc.p(0, height))
        layer:addChild(layerBg)

        local lblValue = cc.LabelTTF:create()
        lblValue:setFontSize(20)
        lblValue:setAnchorPoint(cc.p(0, 0.5))
        lblValue:setPosition(cc.p(20, height + cellHeight/2))
        local str2 = DataController.LuaEffectController:getEffectFormatStr(config.effect[index], CCCommonUtilsForLua:call("getEffectValueByNum", tonumber(config.effect[index])))
        lblValue:setString(str2)
        layer:addChild(lblValue)

        local lblValue2 = cc.LabelTTF:create()
        lblValue2:setFontSize(20)
        lblValue2:setAnchorPoint(cc.p(1, 0.5))
        lblValue2:setColor(cc.c3b(182, 158, 119))
        lblValue2:setPosition(cc.p(self.ui.m_nodeAttribute:getContentSize().width - 20, height + cellHeight/2))
        str2 = DataController.LuaEffectController:getEffectFormatStr(config.effect[index], config.effectValue[index])
        lblValue2:setString(str2)
        layer:addChild(lblValue2)

        height = height + cellHeight

        local str1 = getLang(DataController.LuaEffectController:getEffectDescStr(config.effect[index]))
        local lblText = cc.Marquee:createFull(str1, {x=0, y=0, width=230, height=20}, 20, 8, cc.MARQUEE_STYLE_LEFT, ccc3(182, 158, 119), cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
        lblText:setAnchorPoint(ccp(0, 0.5))
        lblText:setPosition(cc.p(20, height + cellHeight/2))
        layer:addChild(lblText)

        height = height + cellHeight
    end
    scrollView:setContentSize(cc.size(self.ui.m_nodeAttribute:getContentSize().width, height))
    scrollView:setContentOffset(cc.p(0, self.ui.m_nodeAttribute:getContentSize().height - height))
end

function SoldierTrainingView:onClickShowDetail()
    self.m_isShowPowerList = not self.m_isShowPowerList
    self.ui.m_nodeFeffectList:setVisible(self.m_isShowPowerList)
    if self.m_isShowPowerList and self.m_currentData then
        self:setAttributeList(self.m_currentData)
    end
end

function SoldierTrainingView:onClickMaskList()
    if self.m_isShowPowerList then
        self.m_isShowPowerList = false
        self.ui.m_nodeFeffectList:setVisible(self.m_isShowPowerList)
    end
end

function SoldierTrainingView:onClickShowSkillAttr()
    local skillId
    if not self.m_currentData.skill then
        skillId = self.m_ctrl:getSkillIdByArmyId(self.m_currentData.id).id
    else
        skillId = self.m_currentData.skill[self.m_skillIndex].id
    end
    local view = Drequire("game.SoldierTraining.SoldierTrainingSkillAttrView"):create(skillId)
    PopupViewController:addPopupView(view)
end

--- 特效 ---------------------------------------------------

function SoldierTrainingView:showUnlockAnimation(callback)
    if not self.m_spineUnlock then
        local animationObj = self.m_ctrl:createAnimation("sk_soldierTraining_unlock.atlas", "sk_soldierTraining_unlock.json")
        if not animationObj then
            return
        end
        self.ui.m_nodeUnlockAniParent:addChild(animationObj)
        self.m_spineUnlock = animationObj
    end
    local function spineEventComplete(event)
        self.m_spineUnlock:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        if callback then
            callback()
        end
    end
    self.m_spineUnlock:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
    self.m_spineUnlock:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
    self.m_spineUnlock:setAnimation(0, "animation", false)
end

function SoldierTrainingView:showLevelUpAnimation(callback)
    if not self.m_spineLevelUp then
        local animationObj = self.m_ctrl:createAnimation("sk_soldierTraining_levelup.atlas", "sk_soldierTraining_levelup.json")
        if not animationObj then
            return
        end
        self.ui.m_nodeUnlockAniParent:addChild(animationObj)
        self.m_spineLevelUp = animationObj
        self.m_spineLevelUp:setScale(1.35)
    end
    local function spineEventComplete(event)
        self.m_spineLevelUp:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        if callback then
            callback()
        end
    end
    self.m_spineLevelUp:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
    self.m_spineLevelUp:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
    self.m_spineLevelUp:setAnimation(0, "animation", false)
end

function SoldierTrainingView:flyToSkill(isBack, callback, callback2, index)
    local startPos = self.ui.m_nodeUnlockAniParent:getParent():convertToWorldSpace(cc.p(self.ui.m_nodeUnlockAniParent:getPosition()))
    startPos = self.ui.m_nodeEffectParent:convertToNodeSpace(startPos)

    local func = function(cell)
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
        local plistPath = rootPath.."skinparticle/soldierTraining_maoxiandao_lizi_04"
        local node = ParticleController:call("createParticleForLua", plistPath)
        if not node then
            return
        end

        self.ui.m_nodeEffectParent:addChild(node)
        local endPos = cell:getParent():convertToWorldSpace(cc.p(cell:getPosition()))
        endPos = self.ui.m_nodeEffectParent:convertToNodeSpace(endPos)
        local szie = cell:getContentSize()
        endPos = cc.p(endPos.x + szie.width/2, endPos.y + szie.height/2)
        local action
        if isBack then
            node:setPosition(endPos)
            action = cc.MoveTo:create(1, startPos)
        else
            node:setPosition(startPos)
            action = cc.MoveTo:create(1, endPos)
        end
        local callFunc = cc.CallFunc:create(function()
            node:removeFromParent()
            if callback then
                callback()
            end
        end)
        local seqAction = cc.Sequence:create(action, callFunc)
        node:runAction(seqAction)
    end

    for _, cell in ipairs(self.m_skillCells) do
        if index then
            if _ == index then
                func(cell)
            end
        else
            func(cell)
        end
    end

    if not isBack then
        local delayAction = cc.DelayTime:create(0.9)
        local callFunc2 = cc.CallFunc:create(function()
            if callback2 then
                callback2()
            end
        end)
        local seqAction2 = cc.Sequence:create(delayAction, callFunc2)
        self.ui.m_nodeEffectParent:runAction(seqAction2)
    end
end

function SoldierTrainingView:addSkillCell(cell)
    if not self.m_skillCells then
        self.m_skillCells = {}
    end
    table.insert(self.m_skillCells, cell)
end

function SoldierTrainingView:showCellAnimation()
    for _, cell in ipairs(self.m_skillCells) do
        cell:showUnlockAnimation()
    end
end

function SoldierTrainingView:showUnlock()
    local function callback()
        self:onClickSkill()
        local function callback2()
            self:showCellAnimation()
            self.ui.m_btnMaskAll:setVisible(false)
        end
        local function callback3()
            self.ui.m_tableView:setVisible(true)
        end
        self:flyToSkill(false, callback2, callback3)
    end
    self:showUnlockAnimation(callback)
end

function SoldierTrainingView:showLevelUp(index)
    local function callback()
        self:showLevelUpAnimation()
    end
    self:flyToSkill(true, callback, nil, index)
end

--- 升级 ---------------------------------------------------

function SoldierTrainingView:onClickLevelUp()
    if self.m_bottomTabIndex == 0 then
        self.m_ctrl:reqSoldierLevelUp(self.m_currentData.id)
    else
        if self.m_currentData.isLock then
            self.m_ctrl:reqUnlockSkill(self.m_currentData.id)
        else
            local skill = self.m_currentData.skill[self.m_skillIndex]
            self.m_ctrl:reqSkillLevelUp(skill.id, self.m_currentData.id, self.m_skillIndex)
        end
    end
end

return SoldierTrainingView