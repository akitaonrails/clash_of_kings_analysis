--军械库(士兵改造)
local ArmysReformView = class("ArmysReformView",function()
    return PopupBaseView:call("create", 2)
end)
ArmysReformView.__index = ArmysReformView
local qType = QueueType.TYPE_ARMY_REFORM
local ArmysReformInfoNode = Drequire("game.productionSoldier.armysReform.ArmysReformInfoNode")

function ArmysReformView:create(buildKey)
	local view = ArmysReformView.new()
	Drequire("game.productionSoldier.armysReform.ArmysReformView_ui"):create(view)
	if view:initView(buildKey) then 
	 	return view 
	end
end

function ArmysReformView:ctor()
	--永久生效军械兵总量上限
	self.armoryEffectLimitMap = {}
	--永久生效单次训练上限
	self.armoryEffectAlwaysMap = {}
	--单次生效单次训练上限
	self.armoryEffectSingleMap = {}
end

function ArmysReformView:initView(buildKey)
	if FunOpenController:isUnlock("fun_armory", true) == false then
		return false
	end
	self.ctl = DataController.ArmyReformController
	self.buildKey = buildKey
	local buildInfo = FunBuildController:call("getFunbuildForLua", tonumber(buildKey))
    if not buildInfo then
        return false
	end
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 4, true)
    CCLoadSprite:call("loadDynamicResourceByName", "prosoldier_face")
	CCLoadSprite:call("loadDynamicResourceByName", "armament_face")
	CCLoadSprite:call("doResourceByCommonIndex", 200, true)
	CCLoadSprite:call("doResourceByCommonIndex", 202, true)

	self.build_level = buildInfo:getProperty("level")
	self.starNum =  buildInfo:getProperty("starNum")
	self.armyData = {}
	self.newArmyId = "" --选择要强化的新兵种id
	self.originArmyId = "" --需要扣除的兵种id
	self.armyCostBaseValue = 0 --旧兵种扣除基数值
	self.originArmyFree = 0 --旧兵种当前数量
	self.needGoodsId = "" --需要扣除的道具id
	self.goodsCostBaseValue = 0 --道具扣除基数值
	self.goodsCount = 0 --道具当前拥有量
	self:initUI()
	self:initEffectConfig()
	self:setViewData()    
	return true
end

function ArmysReformView:initEffectConfig()
	local xmlData = CCCommonUtilsForLua:getGroupByKey("armament_effect")
	for _, data in pairs(xmlData) do
		if data.type == "1" then
			self.armoryEffectLimitMap[data.objectId] = data
		elseif data.type == "4" then
			self.armoryEffectSingleMap[data.objectId] = data
		elseif data.type == "5" then
			self.armoryEffectAlwaysMap[data.objectId] = data
		end
	end
end

function ArmysReformView:onEnter()
	self:updateData()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("9711479"))
	registerScriptObserver(self,self.updateData,"msg.ArmysReformView.updateData")
	registerScriptObserver(self,self.onSpeedCB,"useMultySpeed_ArmyReform")
end

function ArmysReformView:onExit()
	self.ctl:resetLockCacheData()
	unregisterScriptObserver(self,"msg.ArmysReformView.updateData")
	unregisterScriptObserver(self,"useMultySpeed_ArmyReform")
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end

--界面初始化，创建各个控件
function ArmysReformView:initUI()
    local viewSize = self.ui.m_upListNode:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
    self.ui.m_upListNode:addChild(scrollView)
    self.m_infoScrollView = scrollView

	self.ui.m_trainBtn_Lab:setString(getLang("9711479"))--9711479=装备军械
	self.ui.m_btnTitle1:setString(getLang("9711481"))--9711481=立即装备
	--文本框
	local img = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")  
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
	self.m_editLastTime = "0"--控制数字输出
	local function editCB (strEventName,pSender)
		if tostring(pSender) == "return" then
			self:editBoxEvent()
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
	self.ui.m_editNode:addChild(self.m_editBox)
	--滑动条
	local thunmImg = CCLoadSprite:createSprite("ICON_huakuai.png")
	local progImg = CCLoadSprite:createSprite( "PRO_lvse.png") 
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
    m_sliderBg:setContentSize(self.ui.m_barNode:getContentSize())
    m_sliderBg:setVisible(false)
    progImg:setScaleY((self.ui.m_barNode:getContentSize().height - 6) / progImg:getContentSize().height)
	self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_controlSlider:call("setProgressScaleX", 270 / progImg:getContentSize().width)
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2,self.ui.m_barNode:getContentSize().height / 2))
	self.m_controlSlider:setEnabled( true )
	self.m_controlSlider:setMinimumValue( 0.0 )
	self.m_controlSlider:setMaximumValue( 1.0 )
	self.m_controlSlider:call("setLimitMoveValueEx", 20)

	--注册
  	local function valueChanged(pSender)
	    self:moveSlider()
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
	self.ui.m_barNode:addChild(self.m_controlSlider)
	
	--upArmyInfo
	self.armyInfoNode = ArmysReformInfoNode:create()
	self.armyInfoNode.parent = self
	self.m_infoScrollView:addChild(self.armyInfoNode)
	
	local nodeHeight = self.armyInfoNode:getContentSize().height
    if viewSize.height > nodeHeight then
        self.m_infoScrollView:setTouchEnabled(false)
    end
	
    self.m_infoScrollView:setContentSize(cc.size(viewSize.width, nodeHeight))
    self.m_infoScrollView:setContentOffset(ccp(0, viewSize.height - nodeHeight))
end

--输入框
function ArmysReformView:editBoxEvent()
	local numStr = self.m_editBox:getText()
	local num = 1
	if (numStr ~= "") then
		num = string.gsub(numStr, ",", "")
		num = atoi(num)
	end	
	local trainMax = self:getTrainMaxNum()
	num = math.max(1, num)
	num = math.min(num, trainMax)

	local percent = num / trainMax
	self.m_controlSlider:setValue(percent)
end
--滑动条
function ArmysReformView:moveSlider()
	if self.m_invalideSlider then
		self.m_invalideSlider = false
		return
	end

	local percent = self.m_controlSlider:getValue()
	local prduceNum = self:getTrainMaxNum()
	-- 改成 四舍五入，以减少 百分比 和 绝对值 转换过程中的精度损失
	local num = math.floor(percent * prduceNum + 0.5)
	if (num <= 0 and prduceNum <= 0) then
		num = 1
		self.m_invalideSlider = true
		self.m_controlSlider:setValue(1)
	elseif (num < 1 and prduceNum > 0) then
		self.m_invalideSlider = true
		local value = 1.0 / prduceNum
		self.m_controlSlider:setValue(value)
		num = 1
	end
	self:refreshProduceNumText(num)
end

--解析界面数据
function ArmysReformView:setViewData()
	self.armyData = self.ctl:getArmysData()
	-- dump(self.armyData,"hxq self.armyData is ")
	if #self.armyData > 5 then
		self.ui.m_tableView._saveOriginOffset = true
	end
	for index,info in pairs(self.armyData) do
		info.parent = self
		info.index = index
	end	
	self:updateSelectIndex(self.selectIndex)	
end

--更新/检查队列信息
function ArmysReformView:updateData()
	local creatingId,queueInfo = self.ctl:getMakingingArmyId()
	self.isCreating = (queueInfo ~= nil and creatingId ~= "") --当前是否有正在建造的队列
	if self.isCreating then --当前有正在建造的队列
		self.finishTime = queueInfo:getProperty("finishTime")
		self.queueTotalTime = queueInfo:getProperty("totalTime")
		if self.finishTime > getWorldTime() then
			self:registerUpdateEvent(queueInfo)
		else
			self.isCreating = false
		end
		local name = CCCommonUtilsForLua:getPropByIdGroup("arms",tostring(creatingId),"name")
		self.ui.m_makingTips:setString(getLang("102274",getLang(name)))		
	end
	self.ui:setTableViewDataSource("m_tableView",self.armyData)
	self:updateCostData()

	self:updateNewArmyIndex(self.subIndex)
end

--注册定时器
function ArmysReformView:registerUpdateEvent(queueInfo)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
	if nil == queueInfo then
		return
	end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:updateFrame(dt)
	end, 1, false))
	self:updateFrame()
end

--定时器刷新
function ArmysReformView:updateFrame(dt)
	local now = getWorldTime()
	local lessTime = self.finishTime - now + 3
	if lessTime > 0 then
		self.ui.m_timeText:setString(CC_SECTOA(lessTime))
		local scale = math.min( lessTime/self.queueTotalTime,1)
		self.ui.m_progrossBar:setScaleX(1-scale)
	else
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
			self.entry = nil
		end
		self:updateData()		
	end
end

--[[ 
此逻辑过程的是:
self:updateSelectIndex -> self:setUpListInfo -> ArmysReformInfoNode:updateInfoProp -> self:updateNewArmyIndex -> self:updateCostData
]]
--更新左右滑动兵种选中
function ArmysReformView:updateSelectIndex(index)
	index = index == nil and 1 or index
	if index > #self.armyData then
		return
	end
	if self.selectIndex and self.selectIndex == index then
		return
	end
	self.selectIndex = index
	self.subIndex = 1
	self.ui:setTableViewDataSource("m_tableView",self.armyData)
	self.armyInfo = self.armyData[index]	
	--切换兵种后更新上方士兵显示信息
	self.armyInfoNode:updateInfoProp(self.armyInfo)
end

--通过选定的新兵种来显示刷新消耗条件
function ArmysReformView:updateCostData()
	self.ui.m_needIcon1:removeAllChildren()
	self.ui.m_needIcon2:removeAllChildren()
	self.newArmyId = self.armyInfo[self.subIndex].new_arms_id
	self.originArmyId = self.armyInfo[self.subIndex].arms_id
	self.armyCostBaseValue = self.armyInfo[self.subIndex].arms_cost
	local needGoods = self.armyInfo[self.subIndex].needGoods
	local originArmyInfo = GlobalData:call("getArmyInfoById", self.originArmyId)
	if originArmyInfo then		
		local icon = SoldierIconCell:call("create", originArmyInfo:call("getBodyIcon"), 90,self.originArmyId,true,0,false)
		self.ui.m_needIcon1:addChild(icon)
		--暂时只显示一种道具需要，如果有多种需要重新布局
		local goods = needGoods[1]
		self.needGoodsId = goods.goodsId
		self.goodsCostBaseValue = goods.needNum
		CCCommonUtilsForLua:createGoodsIcon(self.needGoodsId, self.ui.m_needIcon2, CCSize(70, 70))
		self.originArmyFree = originArmyInfo:getProperty("free")
		self.ui.m_needName1:setString(CC_ITOA_K(self.originArmyFree))
		local toolInfo = ToolController:call("getToolInfoForLua",self.needGoodsId)
		local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
		self.goodsCount = cnt
		self.ui.m_needName2:setString(CC_ITOA_K(cnt))
	end
	self:updateNodeState()
end

function ArmysReformView:updateNodeState()
	self.ui.m_cdBarNode:setVisible(self.isCreating)
	self.ui.m_sliderNode:setVisible(not self.isCreating)
	self.ui.m_resourceRootNode:setVisible(not self.isCreating)
	self.ui.m_bottomNode:setVisible(not self.isCreating)
	self.ui.m_btnNode1:setVisible(false)
	self.ui.m_btnNode2:setVisible(false)
	self.ui.m_btnNode3:setVisible(true)		
end

--更新选中新兵种
function ArmysReformView:updateNewArmyIndex(index)
	self.subIndex = index
	self:updateCostData()
	self.m_controlSlider:setValue(1)
	local title = self.armyInfo[index].titleDialog
	self.ui.m_armoryName:setString(getLang(title))
	self.armyInfoNode:refreshLimit()
end

--计算可以改造的最大数量
function ArmysReformView:getTrainMaxNum()
	local resourceMin = math.min(math.floor( self.originArmyFree/self.armyCostBaseValue ),math.floor( self.goodsCount/self.goodsCostBaseValue ))
	local mix_numtype = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", self.newArmyId, "mix_numtype")
	local canTrainNum = self:getMixTypeLimitNum() - self:getMixTypeCurNum()
	local baseCount = self:getSingleBaseCount()
	local t1 = math.min(resourceMin, baseCount)
	return math.min(t1, canTrainNum)
end

function ArmysReformView:getMixTypeLimitNum()
	local soldierLimitMaxMap = ArmyController:call("getLimitMapForLua", "soldierLimitMaxMap")
	local limitMap = dictToLuaTable(soldierLimitMaxMap)
    local newArmyId = self.armyInfo[self.subIndex].new_arms_id
	local mix_numtype = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", newArmyId, "mix_numtype")
	local limit = atoi(limitMap[mix_numtype])
	local limitEffectId = -1
	if self.armoryEffectLimitMap[mix_numtype] then
		limitEffectId = atoi(self.armoryEffectLimitMap[mix_numtype].effect)
	end

	if limitEffectId > 0 then
		limit = limit +  CCCommonUtilsForLua:call("getEffectValueByNum", limitEffectId)
	end

	return limit
end

function ArmysReformView:getMixTypeCurNum()
	local curLimitArmyNumMap = ArmyController:call("getLimitMapForLua", "curLimitArmyNumMap")
	local curMap = dictToLuaTable(curLimitArmyNumMap)
    local newArmyId = self.armyInfo[self.subIndex].new_arms_id
	local mix_numtype = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", newArmyId, "mix_numtype")
	return atoi(curMap[mix_numtype])
end

function ArmysReformView:getSingleBaseCount()
	local base_count = tonumber(self.armyInfo[self.subIndex].base_count) or 1
	local itemId = self.armyInfo[self.subIndex].new_arms_id
	
	local alwaysEffect = -1
	local singleEffect = -1
	local singleGroup = -1
	if self.armoryEffectAlwaysMap[itemId] then
		alwaysEffect = atoi(self.armoryEffectAlwaysMap[itemId].effect)
	end
	
	if self.armoryEffectSingleMap[itemId] then
		singleEffect = atoi(self.armoryEffectSingleMap[itemId].effect)
		singleGroup = self.armoryEffectSingleMap[itemId].group
	end

	if alwaysEffect > 0 then
		base_count = base_count + CCCommonUtilsForLua:call("getEffectValueByNum", alwaysEffect)
	end

	self.minusLimit = base_count  
	
	local cnt = ToolController:call("getCntProductionForLua", tostring(singleGroup))
	if singleEffect > 0 and cnt > 0 then
		base_count = base_count + CCCommonUtilsForLua:call("getEffectValueByNum", singleEffect)
	end
	return base_count
end

function ArmysReformView:getCntProduction()
	local count = 0
	local itemId = self.armyInfo[self.subIndex].new_arms_id
	local singleGroup = -1
	if self.armoryEffectSingleMap[itemId] then
		singleGroup = self.armoryEffectSingleMap[itemId].group
		count = ToolController:call("getCntProductionForLua", tostring(singleGroup))
	end 
	return count
end

function ArmysReformView:minusCntProduction(trainNum)
	local itemId = self.armyInfo[self.subIndex].new_arms_id
	local singleGroup = -1
	if self.armoryEffectSingleMap[itemId] then
		singleGroup = self.armoryEffectSingleMap[itemId].group
	end
	if trainNum > self.minusLimit then
		ToolController:call("minusCntProductionForLua",tostring(singleGroup))
	end
end

function ArmysReformView:refreshAddEft()
	local cnt = self:getCntProduction()
	local effectTxt = "9711585"
	local useEffectTip = "9711583"
	local addY = 30
	if cnt > 0 then
		self.ui.m_effTxt:setString(getLang(effectTxt,CC_ITOA(cnt)))

		local p_width = (self.ui.m_effTxt:getContentSize().width)/2+addY
		local width_max = (cc.Director:getInstance():getIFWinSize().width)/2 - 30

		if p_width >= width_max then
			p_width = width_max
		end
		self.ui.m_getAddEftToolBtn:setPositionX(p_width)
		self.ui.m_getAddEftToolSp:setPositionX(p_width)
		self.ui.m_useAddEftTip:setString("")
		self.ui.m_useAddEftTipMq:setString("")
	else
		self.ui.m_effTxt:setString("")
		self.ui.m_useAddEftTip:setString(getLang(useEffectTip))
		if self.ui.m_useAddEftTip:getContentSize().width > 500 then
			self.ui.m_useAddEftTip:setVisible(false)
			self.ui.m_useAddEftTipMq:setVisible(true)
			self.ui.m_useAddEftTipMq:setString(getLang(useEffectTip))
		else
			self.ui.m_useAddEftTip:setVisible(true)
			self.ui.m_useAddEftTipMq:setVisible(false)
		end
		local p_width = (self.ui.m_useAddEftTip:getContentSize().width)/2+addY
		local width_max = (cc.Director:getInstance():getIFWinSize().width)/2 - 30

		if p_width >= width_max then
			p_width = width_max
		end
		self.ui.m_getAddEftToolBtn:setPositionX(p_width)
		self.ui.m_getAddEftToolSp:setPositionX(p_width)
	end
end

function ArmysReformView:onUseAddEftClick()
	local haveEftTool = self:isHaveAnyAddEftTool()
	if haveEftTool then
        local view = Drequire("game.CommonPopup.UseToolView"):create(self.effectKey, dict, self.effectDialog, self.effectItemIds)
        PopupViewController:addPopupInView(view)
    elseif self.addEftItemId > 0 then
    	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:call("addPopupView", ItemGetMethodView:create(self.addEftItemId))
    end
end

function ArmysReformView:isHaveAnyAddEftTool()
	local itemId = self.armyInfo[self.subIndex].new_arms_id
	self.addEftItemId = 0
	self.effectItemIds = {}
	if self.armoryEffectSingleMap[itemId] then
		self.effectItemIds = splitString(self.armoryEffectSingleMap[itemId].itemid, "|")
		self.effectDialog = self.armoryEffectSingleMap[itemId].dialog
		self.effectKey = self.armoryEffectSingleMap[itemId].key
	end

	if #self.effectItemIds > 0 then
		self.addEftItemId = atoi(self.effectItemIds[1])

		for k,v in pairs(self.effectItemIds) do
			local info = ToolController:call("getToolInfoByIdForLua", tonumber(v))
			if info and (info:call("getCNT") > 0) then
				return true
			end
		end
	end

	return false
end


--刷新造兵数量
function ArmysReformView:refreshProduceNumText(num)
	self.produceNum = num
	self.ui.m_needNum1:setString(CC_CMDITOA(num*self.armyCostBaseValue))
	self.ui.m_needNum2:setString(CC_CMDITOA(num*self.goodsCostBaseValue))
	local produceTime = tonumber(self.armyInfo[self.subIndex].time) or 36000
	self.totalTime = produceTime * self.produceNum
	self.ui.m_timeTxt:setString(format_time(self.totalTime)) --建造时间
	local needGold = CCCommonUtilsForLua:call("getGoldByTime", self.totalTime, qType)
	self.ui.m_btnUseGoldTxt:setString(CC_CMDITOA(needGold))
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local gold = playerInfo:getProperty("gold")
	if gold < needGold then
		self.ui.m_btnUseGoldTxt:setColor(cc.c3b(222,20,20))
	else
		self.ui.m_btnUseGoldTxt:setColor(cc.c3b(255,222,20))
	end
	self.m_editBox:setText(num)
	local isEnabled = self:getTrainMaxNum() > 0
	self.ui.m_immediateBtn:setEnabled(isEnabled)
	self.ui.m_trainBtn:setEnabled(isEnabled)
	self.ui.m_improveBtn:setEnabled(isEnabled)
	self:refreshAddEft()
end

--操作减
function ArmysReformView:onReduceClick()
	local prduceNum = self:getTrainMaxNum()
	local num = math.floor(self.m_controlSlider:getValue()* prduceNum + 0.5)
	num = num - 1
	num = math.max(1, num)

	local percent = (num / prduceNum) + 0.00000001
	self.m_controlSlider:setValue(percent)
end
--操作加
function ArmysReformView:onAddClick()
	local prduceNum = self:getTrainMaxNum()
	local num = math.floor(self.m_controlSlider:getValue()* prduceNum + 0.5)
	num = num + 1
	num = math.min(num,prduceNum)
	if prduceNum <= 0 then
		self.m_controlSlider:setValue(1)
	else
		local percent = num/prduceNum
		self.m_controlSlider:setValue(percent)
	end
end
--士兵获取
function ArmysReformView:onClickNeedBtn1()	
	local originArmyInfo = GlobalData:call("getArmyInfoById", self.originArmyId)
	PopupViewController:call("removeAllPopupView")
	CCCommonUtilsForLua.jumpToTarget(1,originArmyInfo:call("getBuildId"))
end
--道具获取
function ArmysReformView:onClickNeedBtn2()	
	-- PopupViewController:call("removeAllPopupView") -- 2019-10-16 hyp 
	local view = Drequire("game.productionSoldier.armory.ProduceArmoryView"):create(self.buildKey, self.needGoodsId) -- 2019-10-16 hyp 新增可选参数 needGoodsId
	if view then
		PopupViewController:addPopupInView(view)
	end
end
--一键建造
function ArmysReformView:onImmediateBtnClick()
	self.ui.m_immediateBtn:setEnabled(false)
	self.ctl:reqArmyQuickImprove(self.newArmyId,self.produceNum)
end
--普通建造
function ArmysReformView:onTrainBtnClick()
	if self.produceNum < 1 or self.produceNum > self:getTrainMaxNum() then
		LuaController:flyHint("", "", getLang("132371"))--132371=数据异常，请稍后重试
		return
	end	
	-- 加速道具 批量使用
	if isUseMultySpeedOpen(13, self.totalTime) then
		local multySpeedType = 13
		local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(tostring(multySpeedType), tostring(self.totalTime))
		PopupViewController:addPopupView(view)
		return
	else
		self.ctl:reqArmyImprove(self.newArmyId,self.produceNum)
	end	
	self.ui.m_trainBtn:setEnabled(false)
end
--加速按钮
function ArmysReformView:onClearCDClick()
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ARMY_REFORM)        
	if qid ~= QID_MAX then
		if false and CCCommonUtilsForLua:isFunOpenByKey("speedup_UI") then
			local view = Drequire("game.speedup.UseSpeedUpView").create(ItemSpdMenu.ItemSpdMenu_ArmyReform, self.buildKey, qid)
			PopupViewController:call("addPopupInView", view)
		else
			local view = UseSpeedToolView:call("create", ItemSpdMenu.ItemSpdMenu_ArmyReform, self.buildKey, qid)
			PopupViewController:call("addPopupInView", view)
		end
	end
end

function ArmysReformView:onSpeedCB(Ref)
	local tbl = dictToLuaTable(Ref)
	if nil ~= tbl and tbl.multySpeedType then
		local multySpeedType = tbl.multySpeedType
		if tonumber(multySpeedType) == 1 then
            local tempGoodsStr = ""
            if tbl.tempGoodsStr then
                tempGoodsStr = tbl.tempGoodsStr
            end
			self.ctl:reqArmyQuickImprove(self.newArmyId,self.produceNum,tempGoodsStr)
		else
			self.ctl:reqArmyImprove(self.newArmyId,self.produceNum)
		end
	end
end

-- 之前是按照队列时间设计的，现在经玩家反馈，该系统设计修改为不耗时间，此处选择修改方案:
-- 1.线上修改:选择走金币加速，让策划把造兵单位时间改为0，计算后金币实际扣除为0，并且可以造出新兵，虽然可行但是逻辑上不太好
-- 2.5.03版本另起新协议，不走金币加速这个逻辑 搜索delete_armament_queue修改
-- function ArmysReformView:onClickImproveBtn()
-- 	self.ui.m_improveBtn:setEnabled(false)
-- 	self.ctl:reqArmyQuickImprove(self.newArmyId,self.produceNum)
-- end

--5.05.0版本加新协议 真正去掉队列 暂时不去掉C里面队列相关代码 以防策划又想加回队列
function ArmysReformView:onClickImproveBtn()
	self.ui.m_improveBtn:setEnabled(false)
	self:playSpineAni()
end

function ArmysReformView:playSpineAni()
	self:delSpineAni()

	local function completeCb()
		self.ctl:reqArmyApparel(self.newArmyId, self.produceNum)
		self.armyInfoNode:playSpineAni()
	end
	local function removeSpine()
		self:delSpineAni()
	end

	local fenjie1Spine = self.ctl:getSpineAni("fenjie", completeCb)
	local fenjie2Spine = self.ctl:getSpineAni("fenjie", removeSpine)
	if fenjie1Spine and fenjie2Spine then
		fenjie1Spine:setScale(1.1)
		fenjie2Spine:setScale(1.1)
		self.ui.m_fenjieSpine1:addChild(fenjie1Spine)
		self.ui.m_fenjieSpine2:addChild(fenjie2Spine)
	else
		self.ctl:reqArmyApparel(self.newArmyId, self.produceNum)
	end

	self:minusCntProduction(self.produceNum)
end


function ArmysReformView:delSpineAni()
	self.ui.m_fenjieSpine1:removeAllChildren()
	self.ui.m_fenjieSpine2:removeAllChildren()
end

return ArmysReformView