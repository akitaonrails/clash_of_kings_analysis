--[[ 
	戒律大厅：训练
 ]]
local Glory6NewArmyTrainView = class("Glory6NewArmyTrainView", function() return ArcPopupBaseView:call("create", 2) end )
Glory6NewArmyTrainView.__index = Glory6NewArmyTrainView

local NewArmyCell = class("NewArmyCell", function() return CCTableViewCell:new() end )
NewArmyCell.__index = NewArmyCell

local UnlockCell = class("UnlockCell", function() return cc.Node:create() end )
UnlockCell.__index = UnlockCell

local TRAIN_WITH_TIME = 0
local TRAIN_WITH_INSTANT = 1

local TYPE_NEWARMY = 17

local Music_Sfx_city_train = "city_train"

local glory6manager = require("game.Glory6.Glory6Manager")
local EFFECT_NUM_P6 = 666600 --P6兵，造兵增加次数
local EFFECT_NUM_NIGHT = 96000   --14兵，造兵增加次数
local EFFECT_NUM_ANGEL = 96100   --天使兵，造兵增加次数

-------------------------Glory6NewArmyTrainView Start-------------------------

function Glory6NewArmyTrainView:create(buildingKey, isAngleArmy)
	local unlockView = Glory6NewArmyTrainView.new()
	if unlockView:initView(buildingKey, isAngleArmy) then return unlockView end
end

function Glory6NewArmyTrainView:initView(buildingKey, isAngleArmy)
    if FunOpenController:isUnlock("fun_13army", true) == false then
        return false
    end
	CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")

	self.isAngleArmy = isAngleArmy
	self.angelCtrl = require("game.army.angel.AngelArmyController").getInstance()
	self.isExit = false
	local ccbUri = "productionNewSoilderView.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	node:registerScriptHandler(onNodeEvent)
	self:addChild(node)

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		node:setScale(2.4)
	end

	self:setContentSize(getWinSize())

    if isAngleArmy then
        self.m_angellnfoNode:setVisible(true)
        local particle = ParticleController:call("createParticle", "zhanchangrukou")
        self.m_angellnfoNode:addChild(particle)

        self.m_angelLibaoNode:setVisible(true)
        self.m_libaoNode:removeAllChildren()
        local list = LiBaoController.getInstance():getCurLiBaoMapInLua(329)
        if #list > 0 then
            local iconSpr = Drequire("game.LiBao.LibaoExchangeCommonIcon").createByGiftList(list)
            if iconSpr then
                self.m_libaoNode:addChild(iconSpr)
            end
        end
    end

	CCLoadSprite:call("loadDynamicResourceByName", "prosoldier_face")
    CCCommonUtilsForLua:setButtonTitle(self.m_restraint, getLang("10300057"))
    self.m_restraint:setVisible(isFunOpenByKey("restraint_switch"))

	self:initUICreateObj() --初始化UI创建对象
	self:initCCBCreateObj() --初始化CCB创建对象
	self:initCCBObjContactUIObj() --初始化CCB对象联系UI对象
	self:resetByBuildingId(buildingKey) --根据BuildingId重置,这里m_buildingId其实构造时候已经赋值

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		print("touchHandle", eventType, x, y)
		if eventType == "began" and not tolua.isnull(self) then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self.m_resSalesNode:setVisible(false)

	if isAngleArmy then
		self.m_nodeGuard:setVisible(true)
		self.m_labelGuard:setString(getLang("9700205"))	--9700205=设置守城
		local move1 = cc.MoveBy:create(0.5, ccp(0, 20))
		local move2 = cc.MoveBy:create(0.5, ccp(0, -20))
		local sequence = cc.Sequence:create(move1, move2)
		local action = cc.RepeatForever:create(sequence)
		self.m_spr14Arrow:stopAllActions()
		self.m_spr14Arrow:runAction(action)

		if self.angelCtrl:isLuckyAngelOpen() then
			self.m_nodeDetail:setPositionY(-218)
			self.m_makeResNode:setPositionY(0)

			self.m_sales1Label:setString(getLang("175834"))
			self.m_sales2Label:setString("100%")
		end
	else
		self.m_nodeGuard:setVisible(false)
	end
	return true
end

function Glory6NewArmyTrainView:showArcModel()
	self:call("setModelLayerOpacity",0)

	local winSize = cc.Director:sharedDirector():getIFWinSize()
	local scale = winSize.height / 960

	local spr = CCLoadSprite:call("createSprite", "arcdlg.png")
	spr:setAnchorPoint(ccp(0.5, 0.5))
	spr:setRotation(90)
	spr:setScale(6 * scale)
	spr:setPosition(ccp(winSize.width * 0.5, winSize.height * 0.5))
	self:addChild(spr)
end

function Glory6NewArmyTrainView:initUICreateObj()
	local sliderW = 300
	local sliderBg = CCLoadSprite:call("createScale9Sprite", "huadongtiao3.png")
	sliderBg:setInsetBottom(5)
	sliderBg:setInsetLeft(5)
	sliderBg:setInsetRight(5)
	sliderBg:setInsetTop(5)
	sliderBg:setAnchorPoint(ccp(0.5, 0.5))
	sliderBg:setPosition(sliderW / 2, 25)
	sliderBg:setContentSize(cc.size(sliderW, 18))

	local proSp = CCLoadSprite:call("createSprite", "huadongtiao2.png")
	local thuSp = CCLoadSprite:call("createSprite", "huadongtiao1.png")

	self.m_slider = CCSliderBar:call("createSlider", sliderBg, proSp, thuSp)
	self.m_slider:setMinimumValue(0)
	self.m_slider:setMaximumValue(1)
	self.m_slider:call("setProgressScaleX", sliderW / proSp:getContentSize().width)
	self.m_slider:setTag(1)
	self.m_slider:call("setLimitMoveValueEx", 20)
	self.m_slider:setPosition(-60, -59)

	local function valueChanged(pSender)
        self:moveSlider()
    end
    self.m_slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
end

function Glory6NewArmyTrainView:initCCBCreateObj()
	self.m_goldIconPosX = self.m_goldIcon:getPositionX()
	self.m_goldNumPosX = self.m_btnUseGoldTxt:getPositionX()

	local editSize = cc.size(120, 30)
	local winSize = getWinSize()
	local editPic = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")
	editPic:setContentSize(editSize)
	editPic:setInsetBottom(10)
	editPic:setInsetTop(10)
	editPic:setInsetRight(10)
	editPic:setInsetLeft(10)

	self.m_useEditTxt = CCEditBox:create(editSize, editPic)
	self.m_useEditTxt:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
	self.m_useEditTxt:setMaxLength(12)
	self.m_useEditTxt:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	self.m_useEditTxt:setPosition(60, 15)
	self.m_useEditNode:addChild(self.m_useEditTxt)

	local function editCB (strEventName,pSender)  
        if tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn()         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged()     
        end
    end
    self.m_useEditTxt:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

	self.m_numTxt:setString(getLang("104907", ""))
	--self.m_soilderNode:reorderChild(self.m_soldierBg, -10000)
	if (not CCCommonUtilsForLua:call("isFlip")) then
		local txtSize = self.m_numTxt:getContentSize()
		local posX = self.m_numTxt:getPositionX()
		local scaleX = self.m_numTxt:getScaleX()
		self.m_numValueTxt:setPositionX(txtSize.width * scaleX + posX + 5)
	end

	local add = self:call("getExtendHeightWithoutTop")
	self.m_arcNode:setPosition(-450, self.m_arcNode:getPositionY() - 100)
	self.m_soldierNode:setPosition(self.m_soldierNode:getPositionX(), self.m_soldierNode:getPositionY() + add / 2)
	self.m_leftArrow:setPositionY(self.m_leftArrow:getPositionY() + add / 3 * 2)
	self.m_rightArrow:setPositionY(self.m_rightArrow:getPositionY() + add / 3 * 2)
	self.m_nodeShortInfo:setPositionY(self.m_nodeShortInfo:getPositionY())
	self.m_soldierBg:setPositionY(self.m_soldierBg:getPositionY() + 100)
	self.m_topNode:setPosition(winSize.width / 2, winSize.height)

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		self.m_arcNode:setPosition(-450, self.m_arcNode:getPositionY() + 20)
		self.m_soldierBg:setPositionY(self.m_soldierBg:getPositionY() - 150)
		self.m_leftArrow:setPositionY(self.m_leftArrow:getPositionY() + 100)
		self.m_rightArrow:setPositionY(self.m_rightArrow:getPositionY() + 100)
		self.m_topNode:setPosition(winSize.width / 2, winSize.height + 60)
		self.m_topNode:setScale(2.4)
	end

	self.m_topNode:retain()
	self.m_topNode:removeFromParent()
	self:addChild(self.m_topNode)
	self.m_topNode:release()

	self.m_cdBarNode:setVisible(false)

	local posX, posY = self.m_progressBar:getPosition()
	local barSize = self.m_progressBar:getContentSize()
	self.m_barClipNode = CCClipNode:call("create", barSize.width, barSize.height)
	self.m_progressBar:getParent():addChild(self.m_barClipNode)
	self.m_barClipNode:setAnchorPoint(ccp(0, 0))
	self.m_progressBar:retain()
	self.m_progressBar:removeFromParent()
	self.m_barClipNode:addChild(self.m_progressBar)
	self.m_progressBar:setPosition(0, 0)
	self.m_progressBar:release()
	self.m_barClipNode:setPosition(posX, posY)

	--各项属性
	self.m_txtAttack:setString(getLang("103600") .. ": ")
	self.m_txtDefence:setString(getLang("103601") .. ": ")
	self.m_txtHP:setString(getLang("103605") .. ": ")

	--初始化各个条
	self.m_clipHP = self:setNodeClip(self.m_barHP, ccp(0, 0))
	self.m_clipDefense = self:setNodeClip(self.m_barDefence, ccp(0, 0))
	self.m_clipAttack = self:setNodeClip(self.m_barAttack, ccp(0, 0))
	--幸运日文字
	self.m_luckyDayLabel = CCLabelIF:call("create","")
	self.m_luckyDayLabel:setVisible(false)
	self.m_luckyDayLabel:call("setAnchorPoint",ccp(0.5,1))
	self.m_luckyDayLabel:call("setColor",cc.c3b(255,0,0))
	local winSize = getWinSize()
	local fortPosx,fortPosy = winSize.width*0.5,0
	if not CCCommonUtilsForLua:call("isIosAndroidPad") then
		
		self.m_luckyDayLabel:setPosition(ccp(0, -205))
		self.m_luckyDayLabel:call("setFontSize",18)
		self.m_luckyDayLabel:call("setDimensions",CCSize(winSize.width-50,0))
		fortPosy = self.m_luckyDayLabel:getPositionY() - 60
	else		
		self.m_luckyDayLabel:setPosition(ccp(0, - 340))
		self.m_luckyDayLabel:call("setFontSize",40)
		self.m_luckyDayLabel:call("setDimensions",CCSize(winSize.width-100,0))
		fortPosy = self.m_luckyDayLabel:getPositionY() - 100
	end
	self.m_topNode:addChild(self.m_luckyDayLabel)
	
end
function Glory6NewArmyTrainView:refreshLuckyDayTxt()
	local luckyDay = CLuckdayController:call("getInstance")
    if (luckyDay:call("checkLuckyDayType",3))then
		self.m_luckyDayLabel:setVisible(true)
		self.m_luckyDayLabel:call("setString",luckyDay:call("getLuckyDayEffectDialog"))
	else
		self.m_luckyDayLabel:setVisible(false)
	end
end
function Glory6NewArmyTrainView:editBoxTextChanged()
end

function Glory6NewArmyTrainView:editBoxReturn()
	local numStr = self.m_useEditTxt:getText()
	local num = 1
	if (numStr ~= "") then
		num = string.gsub(numStr, ",", "")
		num = atoi(num)
	end
	
	local trainMax = self:getTrainMax()
	num = math.max(1, num)
	num = math.min(num, trainMax)

	local percent = num / trainMax
	self.m_slider:call("setValueForLua", percent)
end

function Glory6NewArmyTrainView:initCCBObjContactUIObj()
	if (self.m_sliderNode and self.m_slider) then
		self.m_sliderNode:addChild(self.m_slider, 1)
	end
end

function Glory6NewArmyTrainView:resetByBuildingId(buildingKey)
 	self:resetSomeUI()					-- 重置部分UI
	self:initGameLogic(buildingKey)		-- 初始化游戏逻辑
	self:initLayout()					-- 初始化布局
	self:resetSomeCCBObjByBuildingId()	-- 根据m_buildingId重置局部CCB对象
end

function Glory6NewArmyTrainView:resetSomeUI()
	self:call("setModelLayerOpacity",0)
    if (self.m_nodeBlack) then
    	self.m_nodeBlack:removeFromParent()
    	self.m_nodeBlack = nil
	end
	
	if self.isAngleArmy then
		local x = 20
		local offset = 100
		self.m_woodNode:setPositionX(x)
		x = x + offset
		self.m_foodNode:setPositionX(x)
		x = x + offset
		self.m_ironNode:setPositionX(x)
		x = x + offset
		self.m_stoneNode:setPositionX(x)
		x = x + offset
		self.m_itemNode:setPositionX(x)
		x = x + offset
		self.m_item2Node:setPositionX(x)
	else
		self.m_item2Node:setVisible(false)
	end
end

function Glory6NewArmyTrainView:sort(armyId1, armyId2)
	local armyInfo1 = GlobalData:call("getArmyInfoById", armyId1)
	local armyInfo2 = GlobalData:call("getArmyInfoById", armyId2)
	local unlockLevel1 = armyInfo1:getProperty("unlockLevel")
	local unlockLevel2 = armyInfo2:getProperty("unlockLevel")

	local unlockState1 = false
	local unlockState2 = false

	local scienceId1, scienceLv1 = glory6manager.getTrainScienceInfo(armyId1)
	local scienceId2, scienceLv2 = glory6manager.getTrainScienceInfo(armyId2)

	local highTechData1 = HighTechController.getInstance():getScienceDataById(scienceId1)
	local highTechLv1 = highTechData1 and highTechData1:getCurLevel() or 0

	local highTechData2 = HighTechController.getInstance():getScienceDataById(scienceId2)
	local highTechLv2 = highTechData2 and highTechData2:getCurLevel() or 0

	unlockState1 = (self.m_buildingLevel >= unlockLevel1) and (highTechLv1 >= scienceLv1)
	unlockState2 = (self.m_buildingLevel >= unlockLevel2) and (highTechLv2 >= scienceLv2)

    local group1 = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", armyId1, "group"))
    local group2 = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", armyId2, "group"))
    
    if group1 == group2 then
        if (unlockState1 == unlockState2) then
            if (unlockLevel1 == unlockLevel2) then
                return atoi(armyId1) < atoi(armyId2)
            else
                return unlockLevel1 < unlockLevel2
            end
        else
            if (unlockState1 == false) then
                return false
            else
                return true
            end
        end
    else
        return group1 < group2
    end
end

function Glory6NewArmyTrainView:initGameLogic(buildingKey)
	self.m_buildingKey = buildingKey
	self.buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
	local open_arms = ""
	local buildingId = tostring(math.floor(self.m_buildingKey / 1000))
	if self.isAngleArmy then
		open_arms = CCCommonUtilsForLua:call("getPropByIdGroup","building", buildingId, "angel_army")
        if isFunOpenByKey("night_army") then
            local night_army = CCCommonUtilsForLua:call("getPropByIdGroup","building", buildingId, "night_army")
            if night_army and night_army ~= "" then
                open_arms = string.format("%s|%s", open_arms, night_army)
            end
        end
	else
		open_arms = self.buildInfo:getProperty("open_arms")
	end
	self.m_buildingLevel = self.buildInfo:getProperty("level")
	self.m_buildingName = self.buildInfo:getProperty("name")
	self.m_buildingStarLv = self.buildInfo:getProperty("starNum")
	self.m_buildingUuid = self.buildInfo:getProperty("uuid")

	self.m_bPlayAniInfo = false
	self.m_bSoldiersInTouch = false

	--
	self.m_pos = 1
	self.m_willNum = -1
	self.m_armyIds = ArmyController:call("getCreateSoldierIds", open_arms, false)
	local function sort(armyId1, armyId2) 
		return self:sort(armyId1, armyId2)
	end
	table.sort(self.m_armyIds, sort)
	dump(self.m_armyIds, "self.m_armyIds")

	self.m_armyId = self.m_armyIds[1]
	if self.m_buildingKey > 1000 then
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local key = string.format("%s%s", playerInfo:getProperty("uid"), buildingId)
		local defSoldier = CCUserDefault:sharedUserDefault():getStringForKey(key, "")
		if defSoldier and defSoldier ~= "" then -- 获取上次训练的兵种，如果没有，默认第一个
			local i = #self.m_armyIds
			while i > 1 do
				if defSoldier == self.m_armyIds[i] then
					self.m_pos = i
					i = -1
				end
				i = i - 1
			end
			if self.m_pos <= 0 then
				self.m_pos = 1
			end
		end
	end
	self.m_armyId = self.m_armyIds[self.m_pos]
end

function Glory6NewArmyTrainView:initLayout()
	CCLoadSprite:call("loadDynamicResourceByName", "glory6")
	CCLoadSprite:call("loadDynamicResourceByName", "AngelArmy")
	local function createFunc(index)
        return NewArmyCell.new():create(self.m_armyIds[index + 1])
    end

    local function refreshFunc(cell, index)
        cell:refresh(self.m_armyIds[index + 1])
    end

    local function cellMoveEvent(cell, index)
        self.m_armyId = self.m_armyIds[index + 1]
        self:changeTabInfo(index + 1)

        local armyInfo = GlobalData:call("getArmyInfoById", self.m_armyId)
        local iconName = armyInfo:call("getAttrIcon", 0)
        if iconName ~= "" then
            iconName = iconName .. ".png"
            local tmpIcon = CCLoadSprite:createSprite(iconName)
            CCCommonUtilsForLua:call("setButtonSprite", self.m_angellnfoBtn, iconName)
            self.m_angellnfoBtn:setPreferredSize(tmpIcon:getContentSize())
        end

        local descVec = {}
        armyInfo:call("getAttrDesc", 0, descVec)
        self.m_angellnfoLabel:setString(getLang(descVec[1]))
    end

    self.m_tableViewList = require("game.utility.TableViewCircle").new({
    	size = cc.size(900, 626),
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = #self.m_armyIds,
        cellSize    = cc.size(900, 626),
    })

	if self.m_tableViewList and self.m_pos and self.m_pos > 0 then
        self.m_tableViewList:moveNextCell(self.m_pos - 1, false)
	end

	-- 2019-10-23 hyp 防止之前的版本看见第五个节点，全部更新以后可以删除
	-- local found = false
	-- for i = #self.m_armyIds, 1, -1 do
	-- 	if "107313" == self.m_armyIds[i] then
	-- 		found = true
	-- 		break
	-- 	end
	-- end
	-- self["m_soilderTabNode5"]:setVisible(found)
    self.m_arcNode:addChild(self.m_tableViewList)

    if isFunOpenByKey("night_army") then
        self.m_soilderTabRoot:setPositionX(212)
    else
        self.m_soilderTabRoot:setPositionX(262)
        for index = 5, 8 do
            self["m_soilderTabNode" .. index]:setVisible(false)
        end
    end
end

function Glory6NewArmyTrainView:resetSomeCCBObjByBuildingId()
	self.m_btnTitle1:setString(getLang("102132"))
	CCCommonUtilsForLua:setButtonTitle(self.m_trainBtn, getLang("102131"))

	self.haveClick = false

	--训练数目的滑条
	self.m_invalideSlider = false
	--默认训练数量由精铁决定,超过最大训练数量取最大数量
	self:setDefaultTrain()

	--石台
	self.m_soldierBg:setVisible(false)

	--训练士兵的剩余时间显示
	self.m_qid = QID_MAX
	self.m_cdBarNode:setVisible(false)
	self.m_bottomNode:setVisible(true)
	self.m_resNode:setVisible(true)

	local qType = -1
	if self.isAngleArmy then
		qType = QueueType.TYPE_ANGLE_ARMY_TRAIN
	else
		local buildType = math.floor(self.m_buildingKey / 1000)
		qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", buildType)
	end
	if (qType ~= -1) then
		self.m_qid = QueueController:call("getMinTimeQidByType", qType)
		if (self.m_qid ~= QID_MAX) then
			local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
			local qInfo = allQueuesInfo[self.m_qid]
			local itemId = QueueController:call("getItemId", qInfo:getProperty("key"))
			local name = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
			self.m_nameText:setString(name)
			self.m_cdBtnTxt:setString(getLang("104903"))	--104903=加速

			self.m_cdBarNode:setVisible(true)
			self.m_bottomNode:setVisible(false)
			self.m_resNode:setVisible(false)
		end
	end

	--设置好位置后再显示资源图标
	self.m_makeResNode:setVisible(true)
	self.m_soldierIconNode:removeAllChildren()
end

function Glory6NewArmyTrainView:setNodeClip(pNode, pAnchor)
	local posX, posY = pNode:getPosition()
	local size = pNode:getContentSize()
	local pClipNode = CCClipNode:call("create", size.width, size.height)
	pNode:getParent():addChild(pClipNode)
	pClipNode:setAnchorPoint(pAnchor)
	pNode:retain()
	pNode:removeFromParent()
	pClipNode:addChild(pNode)
	pNode:setPosition(0, 0)
	pNode:release()
	pClipNode:setPosition(posX, posY)
	return pClipNode
end

function Glory6NewArmyTrainView:setDefaultTrain()
	local trainMax = self:getTrainMax()
	local defaulTrainNum = glory6manager.getDefaultTrainNum(self.m_buildingKey, self.m_armyId)
	local percent = 0
	if trainMax == 0 then
		percent = 1
	else
		percent = defaulTrainNum / trainMax
	end

	self.m_slider:call("setValueForLua", percent)
end

function Glory6NewArmyTrainView:moveSlider(forceClear)
	if (self.m_invalideSlider) then
		self.m_invalideSlider = false
		return
	end
	local armyInfo = self:getCurArmy()
	if armyInfo == nil then return end
	local percent = self.m_slider:call("getValueForLua")
	local trainMax = self:getTrainMax(forceClear)
	local num = math.floor(percent * trainMax)

	if (num <= 0 and trainMax <= 0) then
		num =  1
		self.m_invalideSlider = true
		self.m_slider:call("setValueForLua", 1)
	elseif (num < 1 and trainMax > 0) then
		self.m_invalideSlider = true
		local value = 1.0 / trainMax
		self.m_slider:call("setValueForLua", value)
		num = 1
	end

	self:refreshTrainNumText(num) 
end

function Glory6NewArmyTrainView:getCurArmy()
	return GlobalData:call("getArmyInfoById", self.m_armyId)
end

function Glory6NewArmyTrainView:changeTabInfo(tabIdx)
	local posX, posY = self["m_soilderTabNode" .. tabIdx]:getPosition()
	self.m_soilderTabSprite:setPosition(posX, posY)

	local armyInfo = GlobalData:call("getArmyInfoById", self.m_armyId)
	if not armyInfo then return end 
	local free = armyInfo:getProperty("free")
	local march = armyInfo:getProperty("march")
	self.m_idx = tabIdx
	self.m_numValueTxt:setString(CC_CMDITOAL(free + march))
	self.m_unlockInfoList:removeAllChildren()

	self.luckyAngelReduce = nil
	self.m_resSalesNode:setVisible(false)
	
	local group = self.angelCtrl:getSpecialArmyGroup(self.m_armyId)
	-- if self.isAngleArmy and group == SpecialArmyGroup.ANGEL_ARMY then
	-- 	self.luckyAngelReduce = self.angelCtrl:getLuckyActRate(self.m_armyId)
	-- 	self:refreshSales()
	-- 	if self.angelCtrl:isLuckyAngelOpen() then
	-- 		self.m_resSalesNode:setVisible(true)
	-- 	end
	-- end

	self:setDefaultTrain()
	self:moveSlider()
	self:fresh()
end

function Glory6NewArmyTrainView:refreshTrainNumText(num)
	local effectValue = glory6manager.getTrainResEffect(self.m_buildingUuid)
	local pro = math.max(1 - effectValue, 0.001)

    local group = self.angelCtrl:getSpecialArmyGroup(self.m_armyId)
    local pro2 = 1
    if not self.isAngleArmy or (self.isAngleArmy and group == SpecialArmyGroup.ANGEL_ARMY) then
        local effectValue2 = glory6manager.getTrainResEffectForSpecialArmy(self.isAngleArmy)
        pro2 = 1/(1 + effectValue2)
    end

	local armyInfo = self:getCurArmy()
	local woodNum = armyInfo:getProperty("wood") * num * pro * pro2
	local foodNum = armyInfo:getProperty("food") * num * pro * pro2
	local stoneNum = armyInfo:getProperty("stone") * num * pro * pro2
	local ironNum = armyInfo:getProperty("iron") * num * pro * pro2
	local itemNum = glory6manager.getTrainFineIron(self.m_armyId, num)

	self.m_notEnoughRes = false

	local useGold = 0
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")
	local toolInfo = ToolController:call("getToolInfoByIdForLua", 211508)
	local total_fine_iron = toolInfo:call("getCNT")

	local luckyReduce = 0
	local p6_luckyday_training = CCCommonUtilsForLua:isFunOpenByKey("p6_luckyday_training")
	if p6_luckyday_training then
		luckyReduce = CCCommonUtilsForLua:call("getEffectValueByNum", 453) / 100
	end

	local free = armyInfo:getProperty("free")
	local march = armyInfo:getProperty("march")
	local total = free + march
	self.m_numValueTxt:setString(CC_CMDITOAL(total))

	-- --大天使幸运日
	-- if self.luckyAngelReduce then
	-- 	luckyReduce =  1 - self.luckyAngelReduce
	-- end

	useGold = useGold + self:refreshOneTrainNumText(WorldResourceType.Wood, woodNum, totalWood, self.m_useWoodTxt, luckyReduce)
	useGold = useGold + self:refreshOneTrainNumText(WorldResourceType.Stone, stoneNum, totalStone, self.m_useStoneTxt, luckyReduce)
	useGold = useGold + self:refreshOneTrainNumText(WorldResourceType.Iron, ironNum, totalIron, self.m_useIronTxt, luckyReduce)
	useGold = useGold + self:refreshOneTrainNumText(WorldResourceType.Food, foodNum, totalFood, self.m_useFoodTxt, luckyReduce)
	--幸运日作用号跟精铁作用号互斥 减少效果0
	self:refreshOneTrainNumText(-1, itemNum, total_fine_iron, self.m_useItemTxt, 0)
	if self.isAngleArmy then
	    local items = CCCommonUtilsForLua:call("getPropByIdGroup","arms", self.m_armyId, "items")
		local itemConfig = string.split(items, ";")
		if #itemConfig >= 2 then
			local tInfo = ToolController:call("getToolInfoByIdForLua", atoi(itemConfig[1]))
			local tIcon = CCLoadSprite:call("getSF", string.format("%s.png", tInfo:getProperty("icon")))
			if tIcon then
				self.m_sprItem2:setSpriteFrame(tIcon)
				CCCommonUtilsForLua:call('setSpriteMaxSize', self.m_sprItem2, 38)
			end
			local tCount = tInfo:call("getCNT")
			itemNum = atoi(itemConfig[2]) * num
			self:refreshOneTrainNumText(-1, itemNum, tCount, self.m_useItem2Txt, 0)
		else
			self:refreshOneTrainNumText(-1, 0, 0, self.m_useItem2Txt, 0)
		end
	end
	self.m_useEditTxt:setText(CC_CMDITOA(num))

	local time = self:getTrainTime(num)
	local timeStr = format_time(time)
	self.m_timeTxt:setString(timeStr)

	local buildType = math.floor(self.m_buildingKey / 1000)
	local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", buildType)
	local _tmpGold = CCCommonUtilsForLua:call("getGoldByTime", time, qType) + useGold

	local txtSize = self.m_btnUseGoldTxt:getContentSize()
	local scalex = self.m_btnUseGoldTxt:getScaleX()
	local offx = txtSize.width * scalex / 2
	self.m_goldIcon:setPositionX(self.m_goldIconPosX - offx)
	self.m_btnUseGoldTxt:setPositionX(self.m_goldNumPosX - offx)
	self.m_btnUseGoldTxt:setString(CC_ITOA(_tmpGold))

	self.m_newIcon:setVisible(false)

	local unlockLevel = armyInfo:getProperty("unlockLevel")
	local armyId = armyInfo:getProperty("armyId")
	if (self.m_buildingLevel >= unlockLevel) then
		local newKey = CCUserDefault:sharedUserDefault():getStringForKey(armyId, "")
		if (newKey == 1) then
			self.m_newIcon:setVisible(true)
		end
	end

	local trainMax = self:getTrainMax()
	if (trainMax > 0 and self.m_buildingLevel >= unlockLevel) then
		self.m_immediateBtn:setEnabled(true)
		self.m_trainBtn:setEnabled(true)
	else
		self.m_immediateBtn:setEnabled(false)
		self.m_trainBtn:setEnabled(false)
	end

	self:updateEffTxt()
end

function Glory6NewArmyTrainView:refreshSales()
	local saleStr = string.format("%d%%", self.luckyAngelReduce * 100)
	self.m_sales3Label:setString(saleStr)

	local limit = self.angelCtrl:getLuckyActLimit() 
	local produced = self.angelCtrl:getLuckyAngelCnt(self.m_armyId)
	self.m_curLimitLabel:setString(CC_ITOA_K(produced))
	self.m_maxLimitLabel:setString("/" .. CC_ITOA_K(limit))

	local percent = produced / limit
	percent = percent > 1 and 1 or percent
	percent = percent < 0 and 0 or percent
	self.m_pSalesBar:setScaleX(percent)
	self.m_pSalesBar:setColor(cc.c3b(0,255,0))
end

function Glory6NewArmyTrainView:onClickItem2Add()
	-- 天使兵最后一个道具来源
	local items = CCCommonUtilsForLua:call("getPropByIdGroup","arms", self.m_armyId, "items")
	local itemConfig = string.split(items, ";")
	if #itemConfig >= 2 then
		local itemId = itemConfig[1]
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
		if view then
			PopupViewController:call("addPopupView", view)
		end
	end
end

function Glory6NewArmyTrainView:getEffectId()
    local effectId = EFFECT_NUM_P6
    if glory6manager.isNightArmy(self.m_armyId) then
        effectId = EFFECT_NUM_NIGHT 
    elseif self.isAngleArmy then
        effectId = EFFECT_NUM_ANGEL 
    end
    return effectId
end

function Glory6NewArmyTrainView:updateEffTxt()
    local isNightArmy = glory6manager.isNightArmy(self.m_armyId)
    -- if self.isAngleArmy and not isNightArmy then
    --     self.m_effTxt:setVisible(false)
    --     self.m_getAddEftToolBtn:setVisible(false)
    --     self.m_useAddEftTip:setString("")
    --     return
    -- end

    self.m_effTxt:setVisible(true)
    self.m_getAddEftToolBtn:setVisible(true)
    local effectId = self:getEffectId()

	local cnt = ToolController:call("getCntProductionForLua", tostring(effectId))
	local addY = 30
	if CCCommonUtilsForLua:call("isIosAndroidPad")then
		addY = 60
	end
	if cnt and cnt>0 then
		self.m_effTxt:setString(getLang("123511",CC_ITOA(cnt)))
		self.m_useAddEftTip:setString("")
		
    	local p_width = (self.m_effTxt:getContentSize().width)/2+addY
		local width_max = (cc.Director:getInstance():getIFWinSize().width)/2 - 30

		if p_width >= width_max then
			self.m_effTxt:setDimensions(cc.Director:getInstance():getIFWinSize().width-100,0)
			p_width = width_max
		end
		self.m_getAddEftToolBtn:setPositionX(p_width)
	else
		self.m_effTxt:setString("")
		self.m_useAddEftTip:setString(getLang('4249200'))
		local p_width = (self.m_useAddEftTip:getContentSize().width)/2+addY
		local width_max = (cc.Director:getInstance():getIFWinSize().width)/2 - 30

		if p_width >= width_max then
			self.m_useAddEftTip:setDimensions(cc.Director:getInstance():getIFWinSize().width-100,0)
			p_width = width_max
		end
		self.m_getAddEftToolBtn:setPositionX(p_width)
	end
end

function Glory6NewArmyTrainView:updateView()
	self:changeTabInfo(self.m_idx)
	self:updateEffTxt()
end

function Glory6NewArmyTrainView:refreshOneTrainNumText(resType, needResNum, curResNum, txt, luckyReduce)
	local useGold = 0
	local tmpResNum = needResNum
	
	if luckyReduce > 0 then
		tmpResNum = math.ceil(needResNum * (1 - luckyReduce))
	end

	if tmpResNum > curResNum then
		txt:setColor(cc.c3b(255, 0, 0))
		self.m_notEnoughRes = true

		if resType >= 0 then
			useGold = CCCommonUtilsForLua:call("getResGlodByType", resType, tmpResNum - curResNum)
		end
	else
		txt:setColor(cc.c3b(254, 251, 0))
	end

	txt:setString(CC_ITOA_K(math.floor(tmpResNum)))

	if luckyReduce > 0 then
		local params = {}
		params.lbl = txt
		params.showType = 2
		params.value = CC_ITOA_K(math.floor(tmpResNum))
		params.isEnough = curResNum >= tmpResNum
		params.fontSize = 18
		params.anchor = ccp(0.5, 0.5)
		params.posX = 0
		setLabelReduceX(params)
		
		txt:setString(CC_ITOA_K(needResNum))
	else
		local params = {}
		params.lbl = txt
		params.showType = 0
		setLabelReduceX(params)
	end

	return useGold
end

function Glory6NewArmyTrainView:update(dt)
	self:refreshLuckyDayTxt()
	if self.isAngleArmy then
		local open, left = self.angelCtrl:isLuckyAngelOpen()
		if open then
			if left == 0 then 
				self:updateView() 
				self.m_luckyAngelText:setString(getLang("681296"))
			else
				self.m_luckyAngelText:setString(getLang("52146618", format_time(left)))
			end
		end
	end

	if self.isExit then return end
	if (self.m_qid == QID_MAX) then return end

	local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
	local qInfo = allQueuesInfo[self.m_qid]
	local curTime = GlobalData:call("shared"):call("getWorldTime")
	local startTime = qInfo:getProperty("startTime")
	if (startTime == 0) then qInfo:setProperty("startTime", curTime) end

	local finishTime = qInfo:getProperty("finishTime")
	local sumTime = finishTime - startTime
	local tcurTime = finishTime - curTime
	tcurTime = math.max(0, tcurTime)
	sumTime = math.max(1, sumTime)

	if (finishTime <= 0) then
		tcurTime = 0
		sumTime = 1
	end

	local _qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", math.floor(self.m_buildingKey / 1000))
	self.m_tmpGold = CCCommonUtilsForLua:call("getGoldByTime", tcurTime, _qType)
	MyPrint("self.m_tmpGold", self.m_tmpGold, tcurTime, _qType)
	self.m_cdGoldTxt:setString(CC_ITOA(self.m_tmpGold))

	local pro = tcurTime/ sumTime
	pro = pro > 1 and 1 or pro
	self.m_timeText:setString(CC_SECTOA(tcurTime))

	local totalW = 342
	local w = totalW - pro * totalW
	local height = self.m_progressBar:getContentSize().height
	self.m_barClipNode:setContentSize(cc.size(w, height))

	if (tcurTime <= 0) then
		PopupViewController:call("removeAllPopupView")
	end
end

function Glory6NewArmyTrainView:fresh()
	local armyInfo = self:getCurArmy()
	self.m_soldierIconNode:removeAllChildren()
	self.m_particleNode:removeAllChildren()
	self.m_nodeShortInfo:setVisible(false)

	if (armyInfo == nil) then
		self.m_makeResNode:setVisible(false)
		self.m_bottomNode:setVisible(false)
		self.m_numValueTxt:setString("0")
		return
	end

	if self.isAngleArmy then
		if isFunOpenByKey("14army_attack_anyway") then
			if require("game.army.angel.AngelArmyController").getInstance():isArmySelected(2, self.m_armyId) then
				self.m_labelStateFlag:setString(getLang("9712464"))	--9712464=参与守城战斗
			else
				self.m_labelStateFlag:setString(getLang("9712465"))	--9712465=不参与守城战斗
			end
		else
			local armyId1 = require("game.army.angel.AngelArmyController").getInstance():getSettingArmyByGroup(2, SpecialArmyGroup.ANGEL_ARMY)
			local armyId2 = require("game.army.angel.AngelArmyController").getInstance():getSettingArmyByGroup(2, SpecialArmyGroup.NIGHT_ARMY)
			if armyId1 == self.m_armyId or armyId2 == self.m_armyId then
				self.m_labelStateFlag:setString(getLang("9712464"))	--9712464=参与守城战斗
			else
				self.m_labelStateFlag:setString(getLang("9712465"))	--9712465=不参与守城战斗
			end
		end
	end


	-- 显示当前兵种图标
	local armType = CCCommonUtilsForLua:call("getPropByIdGroup","arms",self.m_armyId,"arm")
	local armPic = string.format("Icon_army_type%s.png", armType)
	local _iconFrame =  CCLoadSprite:call("getSF", armPic)
	if _iconFrame then
		self.m_armyTypeIcon:setVisible(true)
		self.m_armyTypeIcon:setSpriteFrame(_iconFrame)
	end


	self.m_nodeShortInfo:setVisible(true)
	self.m_fAniTick = WorldController:call("getTime") / 1000
	self.m_tipsNode0:setVisible(true)

	local nameStr = armyInfo:call("getName")
	self.m_armyNameLabel:setString(nameStr)

	local realItemId = armyInfo:call("getRealItemId")
	local description2 = CCCommonUtilsForLua:call("getPropById", realItemId, "description2")
	local tipStr = getLang(description2)

	local label = CCLabelIF:call("create1", tipStr)
	label:call("setFontSize", 20)

	local size = label:call("getContentSize")
	local scaleX = label:call("getOriginScaleX")
	if (size.width * scaleX > 400) then
	 	local arr = CCArray:create()
	 	arr:addObject(CCString:create(tipStr))

	 	local rollText = RollingText:call("createForLua", arr, 400, 186, 155, 123)
	 	self.m_tipsNode:removeAllChildren()
	 	self.m_tipsNode:setPositionX(-200)
	 	self.m_tipsNode:addChild(tolua.cast(rollText, "cc.Node"))
 	else
	 	label:call("setColor", cc.c3b(186, 155, 123))
	 	self.m_tipsNode:removeAllChildren()
	 	self.m_tipsNode:setPositionX(0)
	 	self.m_tipsNode:addChild(tolua.cast(label, "cc.Node"))
 	end

 	local unlockInfo = {}
	local showUnlock = false

 	local unlockLevel = armyInfo:getProperty("unlockLevel")
 	unlockInfo[#unlockInfo + 1] = {
		unlockType = 1,
		currentValue = self.m_buildingLevel,
		unlockValue = unlockLevel,
		data = self.buildInfo
	}
	if (self.m_buildingLevel < unlockLevel) then showUnlock = true end

	local scienceId, scienceLv = glory6manager.getTrainScienceInfo(self.m_armyId)
	local highTechData = HighTechController.getInstance():getScienceDataById(scienceId)
	local highTechLv = highTechData and highTechData:getCurLevel() or 0

	unlockInfo[#unlockInfo + 1] = {
		unlockType = 2,
		currentValue = highTechLv,
		unlockValue = scienceLv,
		data = highTechData,
	}

	if (highTechLv < scienceLv) then showUnlock = true end

	if showUnlock == true then
		self.m_makeResNode:setVisible(false)
	 	self.m_bottomNode:setVisible(false)
	 	self.m_numValueTxt:setString("0")
	 	self.m_lockTxt:setVisible(true)
	 	self.m_sliderNode:setVisible(false)

	 	self:addUnlockScrollView(unlockInfo)
	 	return
	 end

	self.m_makeResNode:setVisible(true)
	self.m_bottomNode:setVisible(true)
	self.m_sliderNode:setVisible(true)	 
	self.m_lockTxt:setString("")

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")
	local toolInfo = ToolController:call("getToolInfoByIdForLua", 211508)
	local total_fine_iron = toolInfo:call("getCNT")
	self.m_woodTxt:setString(CC_ITOA(totalWood))
	self.m_stoneTxt:setString(CC_ITOA(totalStone))
	self.m_ironTxt:setString(CC_ITOA(totalIron))
	self.m_foodTxt:setString(CC_ITOA(totalFood))
	self.m_itemTxt:setString(CC_ITOA(total_fine_iron))

	local free = armyInfo:getProperty("free")
	local march = armyInfo:getProperty("march")
	self.m_numValueTxt:setString(CC_CMDITOAL(free + march))

	if (self.m_qid ~= QID_MAX) then
		self.m_cdBarNode:setVisible(true)
		self.m_bottomNode:setVisible(false)
		self.m_resNode:setVisible(false)
	end
end

function Glory6NewArmyTrainView:addUnlockScrollView(unlockInfo)
	self.m_unlockInfoList:removeAllChildren()

    local listSize = self.m_unlockInfoList:getContentSize()

    local node = cc.Node:create()
    local height = 0
    for i = #unlockInfo, 1, -1 do
    	local data = unlockInfo[i]
    	local cell = UnlockCell:create(data)
    	node:addChild(cell)
    	cell:setPositionY(height)

    	local size = cell:getContentSize()
    	height = height + size.height
    end

    node:setAnchorPoint(ccp(0.5, 0.5))
    node:setContentSize(cc.size(550, #unlockInfo * 50))
    node:ignoreAnchorPointForPosition(false)
    node:setPosition(listSize.width / 2, listSize.height / 2)

    self.m_unlockInfoList:addChild(node)
end

function Glory6NewArmyTrainView:initShortInfo()
	self.m_iMaxAttack = 10
	self.m_iMaxDefense = 10
	self.m_iMaxHp = 10

	for i = 1, #self.m_armyIds do
		local armyId = self.m_armyIds[i]
		local armyInfo = GlobalData:call("getArmyInfoById", armyId)
		
		local attack = armyInfo:getProperty("attack")
		local defense = armyInfo:getProperty("defence")
		local health = armyInfo:getProperty("health")

		if (attack > self.m_iMaxAttack) then self.m_iMaxAttack = attack end
		if (defense > self.m_iMaxDefense) then self.m_iMaxDefense = defense end
		if (health > self.m_iMaxHp) then self.m_iMaxHp = health end
	end

	self.m_barAttackBack:setPosition(self.m_clipAttack:getPosition())
	self.m_barDefenceBack:setPosition(self.m_clipDefense:getPosition())
	self.m_barHPBack:setPosition(self.m_clipHP:getPosition())

	self:setCurBarProgress()
end

function Glory6NewArmyTrainView:setCurBarProgress()
	local armyInfo = self:getCurArmy()
	if armyInfo == nil then return end
	self:setBarProgress(1, armyInfo:getProperty("attack"), self.m_iMaxAttack)
	self:setBarProgress(2, armyInfo:getProperty("defence"), self.m_iMaxDefense)
	self:setBarProgress(3, armyInfo:getProperty("health"), self.m_iMaxHp)
end

function Glory6NewArmyTrainView:setBarProgress(proType, value, max)
	local size = self.m_nodeProgress:getContentSize()

	local pro = value / max
	pro = pro > 1 and 1 or pro
	pro = pro < 0 and 0 or pro

	local iWidth = math.floor(pro * size.width)

	local bar
	local barBack

	if (proType == 1) then
		bar = self.m_clipAttack
		barBack = self.m_barAttackBack
	elseif (proType == 2) then
		bar = self.m_clipDefense
		barBack = self.m_barDefenceBack
	elseif (proType == 3) then
		bar = self.m_clipHP
		barBack = self.m_barHPBack
	end
	local s2 = cc.size(iWidth, size.height)

	--背板缩放绘制
	if (barBack) then
		barBack:setPreferredSize(s2)
	end

	--前景裁剪
	if (bar) then
		s2.width = s2.width - 3
		bar:setContentSize(s2)
	end
end

function Glory6NewArmyTrainView:setAniBarProgress(proType, dt, iBeg, iEnd, iMax)
	local dMax = 0.5
	local fCur = 0.0

	if (dt < dMax) then
		fCur = iBeg + (iEnd - iBeg) * (dt / dMax)
	else
		fCur = iEnd
	end

	self:setBarProgress(proType, fCur, iMax)
end

function Glory6NewArmyTrainView:CheckForPlay()
	if (self.m_begArmyId == self.m_armyId) then return end

	--如果玩家拖动的话，就延迟0.5秒播放，防止他想看从1段到10段的差距
    --如果玩家松开的话，那么就立即播放当前的
    -- local fWait = 0.5
    -- if (self.m_bSoldiersInTouch) then
    -- 	local d = os.time() - self.m_fAniTick - fWait
    -- 	if d < 0 then return end
    -- end

    self:StartPlayShortInfo()
end

function Glory6NewArmyTrainView:StartPlayShortInfo()
	--如果现在已经在播放状态了，那么就直接设置到目标
    --如果现在没在播放，加一个播放目标
    if self.m_bPlayAniInfo then return end

  	if self.playEntry then
  		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.playEntry)
  		self.playEntry = nil
  	end

  	local function update(dt) self:PlayShortInfo(dt) end
  	self.playEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
  	self.m_bPlayAniInfo = true
  	self.m_fAniTick = WorldController:call("getTime") / 1000
end

function Glory6NewArmyTrainView:StopPlayShortInfo()
	if self.playEntry then
  		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.playEntry)
  		self.playEntry = nil
  	end
  	self.m_bPlayAniInfo = false
  	self.m_begArmyId = self.m_armyId
  	self:setCurBarProgress()
end

function Glory6NewArmyTrainView:PlayShortInfo(dt)
	local d = WorldController:call("getTime") / 1000 - self.m_fAniTick
	if (d > 0.5) then
		self:StopPlayShortInfo()
	else
		self:SetAniBarProgress(d)
	end
end

function Glory6NewArmyTrainView:SetAniBarProgress(dt)
	MyPrint("SetAniBarProgress", dt)
	local aiBeg = GlobalData:call("getArmyInfoById", self.m_begArmyId)
	local aiEnd = GlobalData:call("getArmyInfoById", self.m_armyId)

	self:setAniBarProgress(1, dt, aiBeg:getProperty("attack"), aiEnd:getProperty("attack"), self.m_iMaxAttack)
	self:setAniBarProgress(2, dt, aiBeg:getProperty("defence"), aiEnd:getProperty("defence"), self.m_iMaxDefense)
	self:setAniBarProgress(3, dt, aiBeg:getProperty("health"), aiEnd:getProperty("health"), self.m_iMaxHp)
end

function Glory6NewArmyTrainView:schedule()
	--local function updatefunc1(dt) self:update(dt) end 
	--self.entry1 = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc1, 1.0, false)
	self.entry1 = scheduleLuaScriptFunc(self, self.update)												
	local function updatefunc2(dt) 
		if not tolua.isnull(self) then
			self:CheckForPlay(dt) 
		end
	end 
	self.entry2 = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc2, 0.0, false)
end

function Glory6NewArmyTrainView:unschedule()
	if self.entry1 then
		--cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry1)
		unscheduleLuaScriptFunc(self.entry1)
		self.entry1 = nil
	end

	if self.entry2 then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry2)
		self.entry2 = nil
	end
end

function Glory6NewArmyTrainView:updateItemNum()
	self:moveSlider()
end

function Glory6NewArmyTrainView:forceUpdateItemNum()
    self:moveSlider(true)
end

function Glory6NewArmyTrainView:onEnter()
	UIComponent:call("showResourceBar", true)
	--UIComponent:call("showPopupView", 1)

	self.isExit = false
	self.m_begArmyId = self.m_armyId
	self:update()
	self:schedule()
	self:initShortInfo()
	self:fresh()
	self:updateEffTxt()
    self:updateItemNum()
	local function callback1(pObj) self:gotoCDPanel(pObj) end
	local function callback2(pObj) self:immediatelyFinishHandle(pObj) end
	local function callback3(pObj) self:fresh(pObj) end
	local function callback4(pObj) self:fresh(pObj) end
	local function callback5(pObj) self:removeWaitInterface(pObj) end 
	local function callback6(pObj) self:sendCommandCB(pObj) end
	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)
	local handler3 = self:registerHandler(callback3)
	local handler4 = self:registerHandler(callback4)
	local handler5 = self:registerHandler(callback5)
	local handler6 = self:registerHandler(callback6)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "glory.train.success")
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "glory.train.success.immediate")
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_UPDATE_ARMY_DATA)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, MSG_CITY_RESOURCES_UPDATE)
	CCSafeNotificationCenter:registerScriptObserver(self, handler5, MSG_QUICK_TROOPS_HARVEST)
	CCSafeNotificationCenter:registerScriptObserver(self,handler6,"useMultySpeed_Glory6")
	registerScriptObserver(self,self.updateItemNum, MSG_TOOL_CHANGE)
	registerScriptObserver(self, self.updateView, "msg.lucky.angel")
    registerScriptObserver(self,self.forceUpdateItemNum, "MSG_STATUS_PUSH")
    registerScriptObserver(self,self.forceUpdateItemNum, "MSG_STATUS_REMOVE_PUSH")
end

function Glory6NewArmyTrainView:onExit()
	self.isExit = true
	self:unschedule()
	self:StopPlayShortInfo()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "glory.train.success")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "glory.train.success.immediate")
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_UPDATE_ARMY_DATA)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_CITY_RESOURCES_UPDATE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_QUICK_TROOPS_HARVEST)
	CCSafeNotificationCenter:unregisterScriptObserver(self,"useMultySpeed_Glory6")
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	unregisterScriptObserver(self, "msg.lucky.angel")
    unregisterScriptObserver(self, "MSG_STATUS_PUSH")
    unregisterScriptObserver(self, "MSG_STATUS_REMOVE_PUSH")
end

function Glory6NewArmyTrainView:gotoCDPanel(pObj)
	if (self.m_isShowRefresh) then return end
	self.m_isWaitingSeverRes = false
	self.haveClick = false
	self:removeWaitInterface()

	CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create("SO_train"))
	PopupViewController:call("goBackPopupView")
	CCSafeNotificationCenter:postNotification(MSG_QUICK_TROOPS, CCString:create(string.format("%d;%d", self.m_buildingKey, 0)))
end

function Glory6NewArmyTrainView:immediatelyFinishHandle(pObj)
	CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create("SO_train"))
	self:removeWaitInterface()
	self.haveClick = false
	self.m_immediateBtn:setEnabled(true)
	self:updateView()
	--兵移动到训练场的动画
	ImperialScene:call("onPlayMoveTroops", self.m_buildingId)
end

function Glory6NewArmyTrainView:onTouchBegan(x, y)
	
end

function Glory6NewArmyTrainView:onTouchEnded(x, y)

end

function Glory6NewArmyTrainView:onImmediateBtnClick()
	if self.haveClick then return end
	self:removeWaitInterface()

	if (not self:checkEnoughFineIron()) then
		local function callback() self:openGetFineIronWayView() end
		local callfunc = cc.CallFunc:create(callback)
		local dialog = YesNoDialog:call("show", getLang("5000088"), callfunc, 0)
		dialog:call("setYesButtonTitle", getLang("105086"))
		return
	end
	
	self.m_waitInterface = GameController:call("showWaitInterface1", self.m_immediateBtn)
	self:train(TRAIN_WITH_INSTANT)
end

function Glory6NewArmyTrainView:openGetFineIronWayView()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:addPopupView(ItemGetMethodView:create(211508))
end

function Glory6NewArmyTrainView:onTrainBtnClick()
	if self.haveClick then return end

	if (not self:checkEmptyQuene()) then
		local function callback() self:gotoCDPanel() end
		local callfunc = cc.CallFunc:create(callback)
		local dialog = YesNoDialog:call("show", getLang("102106"), callfunc, 0)
		dialog:call("setYesButtonTitle", getLang("101507"))
		return
	end

	if (not self:checkEnoughFineIron()) then
		local function callback() self:openGetFineIronWayView() end
		local callfunc = cc.CallFunc:create(callback)
		local dialog = YesNoDialog:call("show", getLang("5000088"), callfunc, 0)	--5000088=精铁不足，无法训练
		dialog:call("setYesButtonTitle", getLang("105086"))							--105086=获取
		return
	end

	if (self.m_notEnoughRes) then
		local trainMax = self:getTrainMax()
		local num = math.floor(self.m_slider:call("getValueForLua") * trainMax)
		if num == 0 then num = 1 end
		if (num > trainMax) then num = trainMax end

		local armyInfo = self:getCurArmy()
		local effectValue = glory6manager.getTrainResEffect()
		local pro = math.max(1 - effectValue, 0.001)

        local group = self.angelCtrl:getSpecialArmyGroup(self.m_armyId)
        local pro2 = 1
        if not self.isAngleArmy or (self.isAngleArmy and group == SpecialArmyGroup.ANGEL_ARMY) then
            local effectValue2 = glory6manager.getTrainResEffectForSpecialArmy(self.isAngleArmy)
            pro2 = 1/(1 + effectValue2)
        end

		local trainNum = num * pro * pro2
		local woodNum = armyInfo:getProperty("wood") * trainNum
		local foodNum = armyInfo:getProperty("food") * trainNum
		local stoneNum = armyInfo:getProperty("stone") * trainNum
		local ironNum = armyInfo:getProperty("iron") * trainNum

		local luckyReduce = 0
		local p6_luckyday_training = CCCommonUtilsForLua:isFunOpenByKey("p6_luckyday_training")
		if p6_luckyday_training then
			luckyReduce = CCCommonUtilsForLua:call("getEffectValueByNum", 453) / 100
		end

		-- if self.luckyAngelReduce then
		-- 	luckyReduce = 1 - self.luckyAngelReduce
		-- end
		
		woodNum = woodNum * (1 - luckyReduce)
		foodNum = foodNum * (1 - luckyReduce)
		stoneNum = stoneNum * (1 - luckyReduce)
		ironNum = ironNum * (1 - luckyReduce)

		local needWood = 0
		local needFood = 0
		local needSilver = 0
		local needStone = 0
		local needIron = 0
		local useGold = 0

		local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
		local totalWood = resourceInfo:call("totalWood")
		local totalStone = resourceInfo:call("totalStone")
		local totalIron = resourceInfo:call("totalIron")
		local totalFood = resourceInfo:call("totalFood")

		if (woodNum > totalWood) then
			needWood = woodNum - totalWood
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Wood, needWood)
		end

		if (stoneNum > totalStone) then
			needStone = stoneNum - totalStone
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Stone, needStone)
		end

		if (ironNum > totalIron) then
			needIron = ironNum - totalIron
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Iron, needIron)
		end

		if (foodNum > totalFood) then
			needFood = foodNum - totalFood
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Food, needFood)
		end

		local function confirm() self:train(TRAIN_WITH_TIME) end
        local handler = self:registerHandler(confirm) 
	  	local view = ConfirmDialogView:call("createForLua", needFood, needWood, needIron, needStone, needSilver, useGold, handler)
        PopupViewController:call("addPopupView", view)
	else
		self:train(TRAIN_WITH_TIME)
	end
end

function Glory6NewArmyTrainView:onInfoBtnClick()
	self:cilckInfoBtn()
end

function Glory6NewArmyTrainView:onUseAddEftClick()
    local isNightArmy = glory6manager.isNightArmy(self.m_armyId)
    local type = USE_TOOL_PRODUCTSOLDIEREFT2
    if isNightArmy then
        type = USE_TOOL_PRODUCTSOLDIEREFT_NIGHT
    elseif self.isAngleArmy then
        type = USE_TOOL_PRODUCTSOLDIEREFT_ANGEL
    end

	if self:isHaveAnyAddEftTool() then
		local dict = CCDictionary:create()
        dict:setObject(CCString:create(type), "type")
        dict:setObject(CCString:create("4249201"), "title")        
        local view = Drequire("game.CommonPopup.UseToolView"):create(type, dict, "4249201")
        PopupViewController:addPopupInView(view)
    elseif nil ~= self.addEftItemId then
    	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:call("addPopupView", ItemGetMethodView:create(self.addEftItemId))
	end
end

function Glory6NewArmyTrainView:isHaveAnyAddEftTool()
	local res = false
	local m_xmlEftToolIds = CCCommonUtilsForLua:getGroupByKey("control") --读取单次造兵加成道具的id{}

	if nil ~= m_xmlEftToolIds then
        local isNightArmy = glory6manager.isNightArmy(self.m_armyId)
        local toolIds = m_xmlEftToolIds["30435111"].k2
        if isNightArmy then
            toolIds = m_xmlEftToolIds["30435111"].k5
        elseif self.isAngleArmy then
            toolIds = m_xmlEftToolIds["30435111"].k6
        end
		toolIds = string.split(toolIds or "", ";")
		if #toolIds > 0 then
			self.addEftItemId = toolIds[1]
		end
		for k,v in pairs(toolIds or {}) do
			local info = ToolController:call("getToolInfoByIdForLua", tonumber(v))
			if info and (info:call("getCNT") > 0) then
				res = true
				break
			end
		end
	end
	return res
end

function Glory6NewArmyTrainView:onAddClick()
	local trainMax = self:getTrainMax()
	local num = math.floor(self.m_slider:call("getValueForLua") * trainMax)
	num = num + 1
	num = math.min(num, trainMax)

	local percent = num / trainMax
	self.m_slider:call("setValueForLua", percent)
end

function Glory6NewArmyTrainView:onReduceClick()
	local trainMax = self:getTrainMax()
	local num = math.floor(self.m_slider:call("getValueForLua")* trainMax)
	num = num - 1
	num = math.max(1, num)

	local percent = num / trainMax
	self.m_slider:call("setValueForLua", percent)
end

function Glory6NewArmyTrainView:onClearCDClick()
	if (self.m_tmpGold > 0) then
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local gold = playerInfo:getProperty("gold")
		if (gold < self.m_tmpGold) then
			YesNoDialog:call("gotoPayTips")
			return
		end
	end

	QueueController:call("startCCDQueue", self.m_qid, "", false, self.m_tmpGold, "", 2)
	PopupViewController:call("removeAllPopupView")
end


function Glory6NewArmyTrainView:onClickRestraint(  )
	-- 兵种克制
	local view = Drequire('game.productionSoldier.RestraintView'):create()
	PopupViewController:addPopupView(view)
end


function Glory6NewArmyTrainView:checkEmptyQuene()
	local qType
	if self.isAngleArmy then
		qType = QueueType.TYPE_ANGLE_ARMY_TRAIN
	else
		qType = QueueType.TYPE_NEWARMY
	end
	local qid = QueueController:call("getMinTimeQidByType", qType)
	local qInfo = QueueController:call("getQueueInfoByQid", qid)
	local ret = true
	if qInfo then
		local curTime = qInfo:call("getTime")
		local finishTime = qInfo:getProperty("finishTime")
		if (finishTime > curTime) then
			ret = false
		end
	end

	return ret
end

function Glory6NewArmyTrainView:checkEnoughFineIron()
	local toolInfo = ToolController:call("getToolInfoByIdForLua", 211508)
	local cnt = toolInfo:call("getCNT")

	local trainMax = self:getTrainMax()
	local num = math.floor(self.m_slider:call("getValueForLua") * trainMax)
	if (num == 0) then num = 1 end
	if (num > trainMax) then num = trainMax end

	local need_fine_iron = glory6manager.getTrainFineIron(self.m_armyId, num)
	
	-- if self.luckyAngelReduce then
	-- 	need_fine_iron = math.ceil(need_fine_iron * self.luckyAngelReduce)
	-- end
	
	return cnt >= need_fine_iron
end

function Glory6NewArmyTrainView:minusCntProduction(group)
	ToolController:call("minusCntProductionForLua",tostring(group))
end

function Glory6NewArmyTrainView:train(trainType)
	local armyInfo = self:getCurArmy()
	if (not self:checkEmptyQuene() and trainType == 0) then
		local function callback() self:gotoCDPanel() end
		local callfunc = cc.CallFunc:create(callback)
		local dialog = YesNoDialog:call("show", getLang("102106"), callfunc, 0)
		dialog:call("setYesButtonTitle", getLang("101507"))
		return
	end

	local armyId = armyInfo:getProperty("armyId")
	if (armyId == "") then return end

	local trainMax = self:getTrainMax()
	local num = math.floor(self.m_slider:call("getValueForLua") * trainMax)
	if (num == 0) then num = 1 end
	if (num > trainMax) then num = trainMax end

	local effectValue = glory6manager.getTrainResEffect(self.m_buildingUuid)
	local pro = math.max(1 - effectValue, 0.001)

    local group = self.angelCtrl:getSpecialArmyGroup(self.m_armyId)
    local pro2 = 1
    if not self.isAngleArmy or (self.isAngleArmy and group == SpecialArmyGroup.ANGEL_ARMY) then
        local effectValue2 = glory6manager.getTrainResEffectForSpecialArmy(self.isAngleArmy)
        pro2 = 1/(1 + effectValue2)
    end

	local trainNum = num * pro * pro2
	local woodNum = armyInfo:getProperty("wood") * trainNum
	local foodNum = armyInfo:getProperty("food") * trainNum
	local stoneNum = armyInfo:getProperty("stone") * trainNum
	local ironNum = armyInfo:getProperty("iron") * trainNum

	local luckyReduce = 0
	local p6_luckyday_training = CCCommonUtilsForLua:isFunOpenByKey("p6_luckyday_training")
	if p6_luckyday_training then
		luckyReduce = CCCommonUtilsForLua:call("getEffectValueByNum", 453) / 100
	end

	-- if self.luckyAngelReduce then
	-- 	luckyReduce = 1 - self.luckyAngelReduce
	-- end
	
	woodNum = woodNum * (1 - luckyReduce)
	foodNum = foodNum * (1 - luckyReduce)
	stoneNum = stoneNum * (1 - luckyReduce)
	ironNum = ironNum * (1 - luckyReduce)

	local needWood = 0
	local needFood = 0
	local needSilver = 0
	local needStone = 0
	local needIron = 0
	local useGold = 0

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")

	if (woodNum > totalWood) then
		needWood = woodNum - totalWood
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Wood, needWood)
	end

	if (stoneNum > totalStone) then
		needStone = stoneNum - totalStone
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Stone, needStone)
	end

	if (ironNum > totalIron) then
		needIron = ironNum - totalIron
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Iron, needIron)
	end

	if (foodNum > totalFood) then
		needFood = foodNum - totalFood
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Food, needFood)
	end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local time = self:getTrainTime(num)
	if (self.m_buildingKey > 1000) then
		local uid = playerInfo:getProperty("uid")
		local key = uid .. tostring(math.floor(self.m_buildingKey / 1000))
		CCUserDefault:sharedUserDefault():setStringForKey(key, armyId)
		CCUserDefault:sharedUserDefault():flush()
	end

	if (trainType == TRAIN_WITH_TIME) then
		local gold = playerInfo:getProperty("gold")
		if (gold < useGold and useGold > 0) then
			YesNoDialog:call("showYesDialog", getLang("E100001"))
			return
		end

		self.haveClick = true
		self.m_isWaitingSeverRes = true

		-- 加速道具 批量使用
		if isUseMultySpeedOpen(7, time) then
			self.m_trainSoldier = num
			self.m_sendArmyId = armyId
			self.m_sendNum = num
			local multySpeedType = 7
		    local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(tostring(multySpeedType), tostring(time))
			PopupViewController:addPopupView(view)
			return
		end

		local cmd = require("game.command.TrainSoldierCmd").create(armyId, num, useGold > 0 and true or false)
		cmd:send()
        local isNightArmy = glory6manager.isNightArmy(self.m_armyId)
        local effectId = self:getEffectId()
		self:minusCntProduction(effectId)
		SoundController:call("playEffects", Music_Sfx_city_train)
	else
		self.m_immediateBtn:setEnabled(false)

		local _qType = -1
		if self.isAngleArmy then
			_qType = QueueType.TYPE_ANGLE_ARMY_TRAIN
		else
			_qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", math.floor(self.m_buildingKey / 1000))
		end
		local gold = CCCommonUtilsForLua:call("getGoldByTime", time, _qType) + useGold
		if (CCCommonUtilsForLua:call("isEnoughResourceByType", WorldResourceType.Gold, gold)) then
			local tmpStr = self.m_useEditTxt:getText()
			local num = atoi(string.gsub(tmpStr, ",", ""))

			local cmd = require("game.command.TrainSoldierImmediatelyCmd").create(armyId, num, 1, 0)
			cmd:send()
            local isNightArmy = glory6manager.isNightArmy(self.m_armyId)
            local effectId = self:getEffectId()
			self:minusCntProduction(effectId)
			
			SoundController:call("playEffects", Music_Sfx_city_train)
			self.haveClick = true
		else
			YesNoDialog:call("gotoPayTips")
		end
	end
end

function Glory6NewArmyTrainView:sendCommandCB( ref )
	local tbl = dictToLuaTable(ref)
	if nil ~= tbl and tbl.multySpeedType then
		local multySpeedType = tbl.multySpeedType
		if tonumber(multySpeedType) == 1 then
			self.m_immediateBtn:setEnabled(false)
			self.haveClick = true
            local tempGoodsStr = "";
            if tbl.tempGoodsStr then
                tempGoodsStr = tbl.tempGoodsStr
            end

			local cmd = require("game.command.TrainSoldierImmediatelyCmd").create(self.m_sendArmyId,self.m_sendNum, 1, tonumber(tbl.multySpeedType), tempGoodsStr)
			cmd:send()
		else
			local cmd = require("game.command.TrainSoldierCmd").create(self.m_sendArmyId,self.m_sendNum, true)
			cmd:send()
		end
		SoundController:call("playEffects", Music_Sfx_city_train)
        local isNightArmy = glory6manager.isNightArmy(self.m_armyId)
        local effectId = self:getEffectId()
		self:minusCntProduction(effectId)
	end
end

function Glory6NewArmyTrainView:getTrainMax(forceClear)
	return glory6manager.getTrainMax(self.m_buildingKey, self.m_armyId, forceClear)
end

function Glory6NewArmyTrainView:getTrainTime(num)
	return glory6manager.getTrainTime(self.m_armyId, num, self.m_buildingUuid)
end

function Glory6NewArmyTrainView:removeWaitInterface()
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
end

function Glory6NewArmyTrainView:cilckInfoBtn()
	local armyInfo = self:getCurArmy()
	if armyInfo == nil then return end
	local dict = CCDictionary:create()
	dict:setObject(armyInfo, "ArmyInfo")
	dict:setObject(CCString:create(tostring(self.m_buildingKey)), "buildId")

	--获取一个倒置的armyIds 别问为什么要这样 因为接口需要这样
	local armyIds = {}
	for i = #self.m_armyIds, 1, -1 do
		armyIds[#armyIds + 1] = self.m_armyIds[i]
	end

	local lua_path = "game.soldier.SoldierInfoView"
	
	if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
		lua_path = "game.soldier.SoldierInfoView_v2025"
   end 
    package.loaded[lua_path] = nil
    require(lua_path)
    local buildId = armyInfo:call("getBuildId")
    local bid = FunBuildController:call("getMaxLvBuildByType", buildId)
    local view = SoldierMoreInfoView:create(armyInfo,bid,armyIds,true)
    PopupViewController:call("getInstance"):call("addPopupView",view)
	
end

function Glory6NewArmyTrainView:onLeftBtnClick()
	if (self.m_tableViewList and self.m_idx) then
		local index = self.m_idx - 2
		--if index < 0 then index = #self.m_armyIds end
		self.m_tableViewList:getContainer():stopAllActions()
		self.m_tableViewList:moveNextCell(index, false)
	end
end

function Glory6NewArmyTrainView:onRightBtnClick()
	if (self.m_tableViewList and self.m_idx) then
		local index = self.m_idx
		--if index > #self.m_armyIds then index = #self.m_armyIds end
		self.m_tableViewList:getContainer():stopAllActions()
		self.m_tableViewList:moveNextCell(index, false)
	end
end

function Glory6NewArmyTrainView:onClickBtnGuard()
	require("game.army.angel.AngelArmyController").getInstance():openSettingView(2)
end

function Glory6NewArmyTrainView:onAngelInfoDetailClick()
    local params = {}
    params.title = getLang("102271") --102271=详情
    local armyGroup = require("game.army.angel.AngelArmyController").getInstance():getSpecialArmyGroup(self.m_armyId)
    if armyGroup == SpecialArmyGroup.ANGEL_ARMY then
        -- 9712396=敌方士兵数量少于出征数量2%时，将会遭受神圣审判，在战斗开始受到一次攻击。(攻击城堡时不生效)
        params.info = getLang("9712396")
    elseif armyGroup == SpecialArmyGroup.NIGHT_ARMY then
        -- 52246638 = 敌方士兵数量多于出征数量50%时，将会遭受邪恶审判，在战斗开始受到一次攻击，并且攻击和防御降低一定比例。（玩家携带的永夜兵越多，邪恶审判降低敌方的属性越多）
        -- 52246639 = 战斗时，我方受伤的永夜军团士兵有一定几率直接死亡。（无视死转伤效果）
        params.info = string.format("%s\n\n%s", getLang("52246638"), getLang("52246639"))
    end

    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function Glory6NewArmyTrainView:onBtnShowLibao()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("BlackFeather_1")
    PopupViewController:addPopupView(view)
end

-------------------------Glory6NewArmyTrainView End-------------------------

-------------------------NewArmyCell Start-------------------------
function NewArmyCell:create(armyId)
	local armyInfo = GlobalData:call("getArmyInfoById", armyId)
	MyPrint(" NewArmyCell:create", armyId, armyInfo:call("getBodyIcon"))
	--self.pic = CCLoadSprite:call("createSprite", armyInfo:call("getBodyIcon"))
	self.pic = CCLoadSprite:call("createSprite", "ico" .. (tonumber(armyId)) .. ".png")
    self.pic:setPosition(450, 313)
    self.pic:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(cc.size(900, 626))
	local newArmy = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","arms",armyId,"new_arms"))
    if CCCommonUtilsForLua:isIosAndroidPad() or newArmy > 1 then
    	self.pic:setScale(0.8)
    end
    -- if armyId == "107319" then 
    -- 	 self.pic:setPosition(295, 225)
    -- end
    self:addChild(self.pic)
    self:refresh(armyId)
    return self
end

function NewArmyCell:refresh(armyId)
	local armyInfo = GlobalData:call("getArmyInfoById", armyId)
	--MyPrint(" NewArmyCell:refresh", armyId, armyInfo:call("getBodyIcon"), "ico" .. (tonumber(armyId)) .. ".png")
	--local sf = CCLoadSprite:call("loadResource", armyInfo:call("getBodyIcon"))
	local icon = armyInfo:call("getBodyIcon")
	local sf = CCLoadSprite:call("loadResource", icon)
	self.pic:setSpriteFrame(sf)
end
-------------------------NewArmyCell End-------------------------

-------------------------UnlockCell Start-------------------------
function UnlockCell:create(data)
	local node = UnlockCell.new()
	if node:initNode(data) then
		return node
	end
end

function UnlockCell:initNode(data)
	self.m_data = data
	
	local proxy = cc.CCBProxy:create()
	local ccbUri = "productionNewSoilderCell.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)
	local size = node:getContentSize()
	self:setContentSize(size)
	self:addChild(node)

	local unlockType = data.unlockType
	local currentValue = data.currentValue
	local unlockValue = data.unlockValue
	self.unlockType = unlockType
	self.current = currentValue

	self.m_yesSprite:setVisible(currentValue >= unlockValue)
	self.m_noSprite:setVisible(currentValue < unlockValue)
	self.m_gotoBtn:setVisible(currentValue < unlockValue)
	self.m_btnLabel:setVisible(currentValue < unlockValue)
	self.m_btnLabel:setString(getLang("103658"))

	local picName
	if (unlockType == 1) then
		picName = "pic439000_2.png"
		self.m_nameLabel:setString(getLang("5000091", tostring(unlockValue)))			--5000091=需要戒律大厅达到{0}级
	else
		picName = "science_icon.png"
		local techData = data.data
		if techData then
			self.m_nameLabel:setString(getLang("5000092", getLang(techData:getName())))	--5000092=需要研习{0}秘术
		else
			self.m_nameLabel:setString("")
		end
	end
	local pic = CCLoadSprite:call("createSprite", picName)
	CCCommonUtilsForLua:setSpriteMaxSize(pic, 52)
	self.m_picNode:addChild(pic)

	return node
end

function UnlockCell:onGotoBtnClick()
	--先关闭自己
	PopupViewController:call("removeAllPopupView")

	--CCSafeNotificationCenter:postNotification(MSG_MAINSCENCE_SAVEPOS)

	local scene = ImperialScene:call("getInstance")
	if (self.unlockType == 1) then
		local buildInfo = self.m_data.data
		local pos = buildInfo:getProperty("pos")
		local itemId = buildInfo:getProperty("itemId")

		if scene then
        	scene:call("onMoveToBuildAndOpen", itemId, 1) 
        end
		
		if self.current < 30 then
			self:openBuildUpgradeView(itemId)
		else
			local _type = buildInfo:getProperty("type")
			local buildKey = FunBuildController:call("getBuildKey", _type, pos)
			MyPrint("_type, buildKey, pos", _type, buildKey, pos)
			local dict = CCDictionary:create()
			dict:setObject(CCString:create("UpstarView"), "name")
			dict:setObject(CCString:create(tostring(buildKey)), "buildKey")
			dict:setObject(CCString:create(tostring(0)), "pos")
			LuaController:call("openPopViewInLua", dict)
		end
	elseif (self.unlockType == 2) then
		-- local buildingkey = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HIGHTECH)

  --       if scene and buildingkey ~= 0 then
  --       	scene:call("onMoveToBuildAndOpen", buildingkey, 1) 
  --       end

		local HighTechBookView = require("game.HighTech.HighTechView")
		local view = HighTechBookView.create()
		PopupViewController:call("addPopupInView", view)
	end
end

-- 打开建筑升级
function UnlockCell:openBuildUpgradeView(itemId)
    if CCCommonUtilsForLua:isFunOpenByKey("building_opt_upgrade") then
        local params = {buildId=itemId, pos=0}
        local view = Drequire("game.building.BuildUpgradeViewLua"):create(params)
        PopupViewController:addPopupInView(view)
    else
        local dict = CCDictionary:create()
		dict:setObject(CCString:create("BuildUpgradeView"), "name")
		dict:setObject(CCString:create(tostring(itemId)), "buildId")
		dict:setObject(CCString:create(tostring(0)), "pos")
		LuaController:call("openPopViewInLua", dict)
    end
end

-------------------------UnlockCell End-------------------------

return Glory6NewArmyTrainView
