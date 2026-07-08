local ProduceArmoryView = class("ProduceArmoryView",function()
    return ArcPopupBaseView:call("create", 2)
end)
ProduceArmoryView.__index = ProduceArmoryView

local qType = QueueType.TYPE_ARMY_REFORM
local FINE_IRON_ID = 211508 --精铁
local maxResourceCount = 6 --最多扣除6种资源
local resourceNodePos = { --资源Node位置
	[1] = {ccp(0,0)},
	[2] = {ccp(-140,0),ccp(140,0)},
	[3] = {ccp(-180,0),ccp(0,0),ccp(180,0)},
	[4] = {ccp(-120,70),ccp(120,70),ccp(-120,-10),ccp(120,-10)},
	[5] = {ccp(-180,70),ccp(0,70),ccp(180,70),ccp(-90,-10),ccp(90,-10)},
	[6] = {ccp(-180,70),ccp(0,70),ccp(180,70),ccp(-180,-10),ccp(0,-10),ccp(180,-10)}
}

-- 2019-10-16 hyp 新增可选参数 needGoodsId，如果传入了 needGoodsId 参数且能在 m_armamentData 中找到，则将ArcScrollView切换到指定元素
function ProduceArmoryView:create(buildKey, needGoodsId)
	local view = ProduceArmoryView.new()
	Drequire("game.productionSoldier.armory.ProduceArmoryView_ui"):create(view,0)
	if view:initView(buildKey, needGoodsId) then 
	 	return view 
	end
end

function ProduceArmoryView:ctor()
	--永久生效单次训练上限
	self.armoryEffectAlwaysMap = {}
	--单次生效单次训练上限
	self.armoryEffectSingleMap = {}
end

-- 2019-10-16 hyp 新增可选参数 needGoodsId
function ProduceArmoryView:initView(buildKey, needGoodsId)
	if FunOpenController:isUnlock("fun_makeArmament", true) == false then
		return false
	end
	self.ctl = DataController.ArmamentController
	local buildInfo = FunBuildController:call("getFunbuildForLua", tonumber(buildKey))
	self.buildKey = buildKey
	self.needGoodsId = tostring(needGoodsId) -- 2019-10-16 hyp 新增可选参数 needGoodsId
    if not buildInfo then
        return false
    end
	self.build_level = buildInfo:getProperty("level")
	self.starNum =  buildInfo:getProperty("starNum")
	self:initUI()
	self.selectIndex = 0
	self.m_armamentData = {} --军械数据	
	self:initEffectConfig()
	self:setViewData()
    return true
end
function ProduceArmoryView:onEnter()
	self:updateData()
	UIComponent:call("showResourceBar", true)	
	registerScriptObserver(self,self.ArcScrollCellChange,"arcButtonClick_ON")
	registerScriptObserver(self,self.updateData,"msg.ProduceArmoryView.updateData")
	registerScriptObserver(self,self.onSpeedCB,"useMultySpeed_Armament")
	local function callback1(pObj) self:refreshView(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_CITY_RESOURCES_UPDATE)	
end

function ProduceArmoryView:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
	unregisterScriptObserver(self,"arcButtonClick_ON")
	unregisterScriptObserver(self,"msg.ProduceArmoryView.updateData")
	unregisterScriptObserver(self,"useMultySpeed_Armament")
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_CITY_RESOURCES_UPDATE)
end

function ProduceArmoryView:initEffectConfig()
	local xmlData = CCCommonUtilsForLua:getGroupByKey("armament_effect")
	for _, data in pairs(xmlData) do
		if data.type == "2" then
			self.armoryEffectSingleMap[data.objectId] = data
		elseif data.type == "3" then
			self.armoryEffectAlwaysMap[data.objectId] = data
		end
	end
end

--注册定时器
function ProduceArmoryView:registerUpdateEvent(queueInfo)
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

--输入框/滑动条
function ProduceArmoryView:initUI()
	local realSize = cc.Director:getInstance():getIFWinSize()
	local _addH = (realSize.height - 852)/2
    if CCCommonUtilsForLua:isIosAndroidPad() then
        _addH = (realSize.height - 852*2.4)/2
	end
	self.ui.m_arcNode:setPositionY(self.ui.m_arcNode:getPositionY() + _addH)
	self.ui.m_showNode:setPositionY(self.ui.m_showNode:getPositionY() + _addH)
	self.ui.m_trainBtn_Lab:setString(getLang("9711478"))--9711478=制造军械
	self.ui.m_btnTitle1:setString(getLang("9711480"))--9711480=立即制造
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
	
	--特效
	self.ui.m_particleNode:removeAllChildren()
	local particleName = "WeaponsFire_Wood"
	for i=2,6 do
		local get_particle_name =string.format("%s_%d",particleName,i)
		local particle = ParticleController:call("createParticle",get_particle_name)
		self.ui.m_particleNode:addChild(particle)
	end
	--动画
	local moveBy = cc.MoveTo:create(1.5,ccp(0,15))
	local moveRBy = cc.MoveTo:create(1.5,ccp(0,-15))
	local moveAction = cc.Sequence:create(moveBy, moveRBy)
	local moveForever = cc.RepeatForever:create(moveAction)
	self.ui.m_aniNode:runAction(moveForever)
	--拥有
	self.ui.m_ownLabel:setString(getLang("160111"))
end

--加载界面数据
function ProduceArmoryView:setViewData()
	local temp = self.ctl:getArmamentData()
	for k,v in pairs(temp) do
		table.insert( self.m_armamentData,v)
	end
	table.sort( self.m_armamentData, function(a,b) return tonumber(a.build_lv)>tonumber(b.build_lv) end )
	local m_arcArmament = CCArray:create()	
	local count = 0
	local foundKey = 0 -- 2019-10-16 hyp 查找m_armamentData中对应needGoodsId的元素下标
	for k,v in ipairs(self.m_armamentData) do
		-- 2019-10-16 hyp 
		if self.needGoodsId == v.goods_id then
			foundKey = k
		end

		local name = getLang(v.name)
		local icon = v.icon..".png"
		local isLocked = (tonumber(v.build_lv)) > (self.build_level + self.starNum)
		local info = ArcInfo:call("create",count,name,icon,isLocked,110,-1)
		m_arcArmament:addObject(info)
		v.isLocked = isLocked		
		count = count + 1
	end

	-- 2019-10-16 hyp 如果传入了self.needGoodsId参数且能在m_armamentData中找到，则将ArcScrollView切换到指定元素
	if self.needGoodsId ~= "" and foundKey > 0 then
		self.selectIndex = count - foundKey
	end

	self.armamentCount = count
	self.m_arcScroll = ArcScrollView:call("create",m_arcArmament,2,count-self.selectIndex-1) -- 2019-10-16 hyp 设置ArcScrollView初始元素, m_pos = count-self.selectIndex-1
	self.m_arcScroll = tolua.cast(self.m_arcScroll, "cc.Node")	
	self.ui.m_arcNode:addChild(self.m_arcScroll)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.m_arcNode:setScale(1/2.4)
	end
	self.armamentInfo = self.m_armamentData[count-self.selectIndex]
end
--acrScroll回调
function ProduceArmoryView:ArcScrollCellChange(pObj)
	local index = pObj:objectForKey("index"):getCString()
	self.selectIndex = tonumber(index)+1
	if self.armamentCount >= self.selectIndex then
		self.armamentInfo = self.m_armamentData[self.selectIndex]
	end
	SoundController:call("playEffects", Music_Sfx_click_button)
	self:refreshView()
end

--重进界面/点击制造返回
function ProduceArmoryView:updateData()
	local creatingId,queueInfo = self.ctl:getMakingArmamentId()
	--一键加速返回页面播放制作动画
	if self.isCreating and creatingId == "" then
		self:playSpineAni()
	end
	self.isCreating = creatingId ~= "" --当前是否有正在建造的队列
	if self.isCreating then --当前有正在建造的队列
		self:registerUpdateEvent(queueInfo)
		local name = CCCommonUtilsForLua:getPropByIdGroup("goods",tostring(creatingId),"name")
		self.ui.m_makingTips:setString(getLang("102274",getLang(name)))
	end
	self:refreshView()
end

--刷新界面/资源更新重新计算
function ProduceArmoryView:refreshView()	
	--initResourceNode
	local costCount = math.min(self.armamentInfo.costCount,maxResourceCount)
	for i=1,maxResourceCount do
		self.ui["m_resIconNode"..i]:removeAllChildren()
		self.ui["m_resNeedNum"..i]:setString("")
		self.ui["m_resStorageNum"..i]:setString("")
		if i <= costCount then
			self.ui["m_resourceNode"..i]:setVisible(true)
			local pos = resourceNodePos[costCount][i]
			self.ui["m_resourceNode"..i]:setPosition(pos)			
		else
			self.ui["m_resourceNode"..i]:setVisible(false)
		end
	end
	local itemIconName = CCCommonUtilsForLua:getPropByIdGroup("goods",self.armamentInfo.goods_id,"icon")..".png"	
	local sf = CCLoadSprite:call("getSF",itemIconName)
	if sf then
		local icon = CCLoadSprite:createSprite(itemIconName)
		self.ui.m_itemPicNode:removeAllChildren()
		icon:setScale(2)
		icon:setAnchorPoint(ccp(0.5,0))
		self.ui.m_itemPicNode:addChild(icon)
		CCCommonUtilsForLua:call("setSpriteGray", icon, self.armamentInfo.isLocked)
	end
	local desc = CCCommonUtilsForLua:getPropByIdGroup("goods",self.armamentInfo.goods_id,"description")
	self.ui.m_itemDescTxt:setString(getLang(desc))
	self.m_controlSlider:setValue(1)
	self.ui.m_armoryName:setString(getLang(self.armamentInfo.name))
	local function setResourceIcon(needInfo,index)
		local type = needInfo.type
		local iconName = ""
		if type == "food" then
			iconName = "ui_food"
		elseif type == "wood" then
			iconName = "ui_wood"
		elseif type == "iron" then
			iconName = "ui_iron"
		elseif type == "stone" then
			iconName = "ui_silver"
		elseif type == "fine_iron" then --精铁配值/100
			iconName = "item1133"
		elseif type == "goods" then
			iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", needInfo.itemId, "icon")
		end
		local icon = CCLoadSprite:createSprite(iconName..".png")
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 48, true)
		self.ui["m_resIconNode"..index]:addChild(icon)
	end
	local costInfo = self.armamentInfo.costInfo	
	-- dump(costInfo,"hxq costInfo is ")
	-- self.isResourceEnough = true
	-- self.isGoodsEnough = true
	for i=1,costCount do
		local info = costInfo[i]
		setResourceIcon(info,i)
	end
	self:refreshNodeBtnState()

	local tInfo = ToolController:call("getToolInfoForLua", atoi(self.armamentInfo.goods_id))
	if tInfo then
		local cnt = tInfo:call("getCNT")
		self.ui.m_ownNumLabel:setString(CC_CMDITOA(cnt))
	end

	self:refreshAddEft()
end

--更新资源消耗
function ProduceArmoryView:updateResourceNeedValue()
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")
	local toolInfo = ToolController:call("getToolInfoByIdForLua", FINE_IRON_ID) --精铁总数量
	local total_fine_iron = toolInfo:call("getCNT")	
	local function setResourceNode(needInfo,index)
		local useGold = 0
		local needNum = 0
		local resType
		local type = needInfo.type
		local needValue = self.produceNum * needInfo.need
		local totalNum = 0
		self.ui["m_resNeedNum"..index]:setColor(cc.c3b(255,255,255))
		if type == "food" then
			totalNum = totalFood
			resType = WorldResourceType.Food
		elseif type == "wood" then
			resType = WorldResourceType.Wood
			totalNum = totalWood
		elseif type == "iron" then
			resType = WorldResourceType.Iron
			totalNum = totalIron
		elseif type == "stone" then
			resType = WorldResourceType.Stone
			totalNum = totalStone
		elseif type == "fine_iron" then --精铁配值/100
			totalNum = total_fine_iron
			needValue = math.ceil(self.produceNum * needInfo.need/100)
		elseif type == "goods" then
			local goodsInfo = ToolController:call("getToolInfoByIdForLua", tonumber(type.itemId))
			totalNum = goodsInfo == nil and 0 or goodsInfo:call("getCNT")
		end
		if totalNum < needValue then
			self.ui["m_resNeedNum"..index]:setColor(cc.c3b(222,20,20))
			if not resType then --道具不足
				self.isGoodsEnough = false			
			else --资源不足
				self.isResourceEnough = false
				needNum = needValue - totalNum	
				useGold = CCCommonUtilsForLua:call("getResGlodByType", resType, needNum)					
			end
		end
		self.ui["m_resNeedNum"..index]:setString(CC_ITOA_K(totalNum))
		self.ui["m_resStorageNum"..index]:setString(CC_ITOA_K(needValue))
		return useGold,needNum
	end
	local costCount = math.min(self.armamentInfo.costCount,maxResourceCount)
	local costInfo = self.armamentInfo.costInfo
	self.isResourceEnough = true
	self.isGoodsEnough = true
	self.resourceNeedGoldTbl = {} --哪些资源不足
	local resourceNeedGold = 0
	for i=1,costCount do
		local info = costInfo[i]
		local needGold,needNum = setResourceNode(info,i)
		if needGold > 0 then
			table.insert(self.resourceNeedGoldTbl, {type=info.type,needNum = needNum,needGold = needGold})
		end
		resourceNeedGold = resourceNeedGold + needGold
	end
	return resourceNeedGold
end

--滑动条
function ProduceArmoryView:moveSlider()
	if self.m_invalideSlider then
		self.m_invalideSlider = false
		return
	end

	local percent = self.m_controlSlider:getValue()
	local prduceNum = self:getArmamentMaxValue()
	-- 改成 四舍五入，以减少 百分比 和 绝对值 转换过程中的精度损失
	local num = math.floor(percent * prduceNum + 0.5)
	if (num <= 0 and prduceNum <= 0) then
		num =  1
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

--输入框
function ProduceArmoryView:editBoxEvent()
	local numStr = self.m_editBox:getText()
	local num = 1
	if (numStr ~= "") then
		num = string.gsub(numStr, ",", "")
		num = atoi(num)
	end
	
	local trainMax = self:getArmamentMaxValue()
	num = math.max(1, num)
	num = math.min(num, trainMax)

	local percent = num / trainMax
	-- dump(percent,"hxq percent is ")
	self.m_controlSlider:setValue(percent)
end

--获取当前选择器械的最大值
function ProduceArmoryView:getArmamentMaxValue()
	local base_count = tonumber(self.armamentInfo.base_count) or 1
	local itemId = self.armamentInfo.goods_id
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

function ProduceArmoryView:getCntProduction()
	local count = 0
	local itemId = self.armamentInfo.goods_id
	local singleGroup = -1
	if self.armoryEffectSingleMap[itemId] then
		singleGroup = self.armoryEffectSingleMap[itemId].group
		count = ToolController:call("getCntProductionForLua", tostring(singleGroup))
	end 
	return count
end

function ProduceArmoryView:minusCntProduction(trainNum)
	local itemId = self.armamentInfo.goods_id
	local singleGroup = -1
	if self.armoryEffectSingleMap[itemId] then
		singleGroup = self.armoryEffectSingleMap[itemId].group
	end

	if trainNum > self.minusLimit then
		ToolController:call("minusCntProductionForLua",tostring(singleGroup))
	end
end

function ProduceArmoryView:refreshAddEft()
	local cnt = self:getCntProduction()
	local effectTxt = "9711584"
	local useEffectTip = "9711582"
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
	else
		self.ui.m_effTxt:setString("")
		self.ui.m_useAddEftTip:setString(getLang(useEffectTip))
		local p_width = (self.ui.m_useAddEftTip:getContentSize().width)/2+addY
		local width_max = (cc.Director:getInstance():getIFWinSize().width)/2 - 30

		if p_width >= width_max then
			p_width = width_max
		end
		self.ui.m_getAddEftToolBtn:setPositionX(p_width)
		self.ui.m_getAddEftToolSp:setPositionX(p_width)
	end
end

function ProduceArmoryView:onUseAddEftClick()
	local haveEftTool = self:isHaveAnyAddEftTool()
	if haveEftTool then
        local view = Drequire("game.CommonPopup.UseToolView"):create(self.effectKey, dict, self.effectDialog, self.effectItemIds)
        PopupViewController:addPopupInView(view)
    elseif self.addEftItemId > 0 then
    	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:call("addPopupView", ItemGetMethodView:create(self.addEftItemId))
    end
end

function ProduceArmoryView:isHaveAnyAddEftTool()
	local itemId = self.armamentInfo.goods_id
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

--刷新数量
function ProduceArmoryView:refreshProduceNumText(num)
	self.produceNum = num
	local resourceNeedGold = self:updateResourceNeedValue()
	local produceTime = tonumber(self.armamentInfo.time) or 36000
	self.totalTime = produceTime * self.produceNum
	self.ui.m_timeTxt:setString(format_time(self.totalTime)) --建造时间
	self.oneKeyNeedGold = CCCommonUtilsForLua:call("getGoldByTime", self.totalTime, qType) + resourceNeedGold
	self.ui.m_btnUseGoldTxt:setString(CC_CMDITOA(self.oneKeyNeedGold))
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local gold = playerInfo:getProperty("gold")
	if gold < self.oneKeyNeedGold then
		self.ui.m_btnUseGoldTxt:setColor(cc.c3b(222,20,20))
	else
		self.ui.m_btnUseGoldTxt:setColor(cc.c3b(255,222,20))
	end
	self.m_editBox:setText(num)
end

--增加次数
function ProduceArmoryView:onClickBuffBtn()
	--TODO
end

--减
function ProduceArmoryView:onReduceClick()
	local prduceNum = self:getArmamentMaxValue()
	local num = math.floor(self.m_controlSlider:getValue()* prduceNum + 0.5)
	num = num - 1
	num = math.max(1, num)

	local percent = (num / prduceNum) + 0.00000001
	self.m_controlSlider:setValue(percent)
end
--加
function ProduceArmoryView:onAddClick()
	local prduceNum = self:getArmamentMaxValue()
	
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

--刷新Node状态
function ProduceArmoryView:refreshNodeBtnState()
	self.ui.m_bottomNode:setVisible(not self.isCreating)
	self.ui.m_buffNode:setVisible(false) --增加次数Node，目前没有该buff道具，取消显示
	self.ui.m_immediateBtn:setEnabled(true)
	self.ui.m_trainBtn:setEnabled(true)
	if self.armamentInfo.isLocked then		
		self.ui.m_resourceRootNode:setVisible(false)
		self.ui.m_sliderNode:setVisible(false)
		-- self.ui.m_buffNode:setVisible(false)
		local needLv = tonumber(self.armamentInfo.build_lv)
		if self.build_level + self.starNum < needLv then
			if needLv > 30 then
				self.ui.m_unlockTipsLabel:setString(getLang("194016")..":\n"..getLang("102024")..getLang("101699",needLv-30)) --达到荣耀{0}
			else
				self.ui.m_unlockTipsLabel:setString(getLang("194016")..":\n"..getLang("10010019",getLang("102024"),needLv)) --10010019=需要{0}达到{1}级才能建造！
			end
		end
		self.ui.m_lockTipNode:setVisible(true)
		self.ui.m_cdBarNode:setVisible(false)
	else
		self.ui.m_sliderNode:setVisible(not self.isCreating)
		self.ui.m_resourceRootNode:setVisible(not self.isCreating)
		-- self.ui.m_buffNode:setVisible(not self.isCreating)	
		self.ui.m_cdBarNode:setVisible(self.isCreating)
		self.ui.m_lockTipNode:setVisible(false)			
	end
end

--定时器刷新
function ProduceArmoryView:updateFrame(dt)
	local _, queueInfo = self.ctl:getMakingArmamentId()
	if queueInfo then
		local finishTime = queueInfo:getProperty("finishTime")
		local queueTotalTime = queueInfo:getProperty("totalTime")
		local now = getWorldTime()
		local lessTime = finishTime - now + 3
		if lessTime > 0 then
			self.ui.m_timeText:setString(CC_SECTOA(lessTime))
			local scale = math.min( lessTime/queueTotalTime,1)
			self.ui.m_progrossBar:setScaleX(1-scale)
		end
	else
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
			self.entry = nil
		end
		self:playSpineAni()
		self:updateData()		
	end
end

--金币快速建造
function ProduceArmoryView:onImmediateBtnClick()
	if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < self.oneKeyNeedGold then
		YesNoDialog:call('gotoPayTips')
		return
	end
	dump(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold"),"hxq 使用前金币数量:前 ")
	self.ctl:reqQuickMakeArmament(self.armamentInfo.goods_id,self.produceNum)
	self:minusCntProduction(self.produceNum)
	self.ui.m_immediateBtn:setEnabled(false)
	self:playSpineAni()
end
--普通建造
function ProduceArmoryView:onTrainBtnClick()
	local armamentId = self.armamentInfo.goods_id
	local num = self.produceNum
	if num < 1 or num > self:getArmamentMaxValue() then
		LuaController:flyHint("", "", getLang("132371"))--132371=数据异常，请稍后重试
		return
	end	
	if not self.isResourceEnough then
		local function confirm()
			self:minusCntProduction(num)
			self.ctl:reqMakeArmament(armamentId,num,true)			
		end
		local needWood = 0
		local needFood = 0
		local needSilver = 0
		local needStone = 0
		local needIron = 0
		local useGold = 0
		for k,v in pairs(self.resourceNeedGoldTbl) do
			local type = v.type
			useGold = useGold + v.needGold
			if type == "food" then
				needFood = v.needNum
			elseif type == "wood" then
				needWood = v.needNum
			elseif type == "stone" then
				needStone = v.needNum
			elseif type == "iron" then
				needIron = v.needNum
			end
		end
		if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < useGold then
			YesNoDialog:call('gotoPayTips')
            return
		end
		local handler = self:registerHandler(confirm) 
		local view = ConfirmDialogView:call("createForLua", needFood, needWood, needIron, needStone, needSilver, useGold, handler)
		PopupViewController:call("addPopupView", view)
	elseif not self.isGoodsEnough then
		CCCommonUtilsForLua:call("flyHint","","",getLang("102198"))
		return
	else
		-- 加速道具 批量使用
		if isUseMultySpeedOpen(12, self.totalTime) then
			local multySpeedType = 12
		    local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(tostring(multySpeedType), tostring(self.totalTime))
			PopupViewController:addPopupView(view)
			return
		else
			self.ctl:reqMakeArmament(self.armamentInfo.goods_id,self.produceNum,false)
			self:minusCntProduction(self.produceNum)
		end		
	end
	self.ui.m_trainBtn:setEnabled(false)
end
--加速按钮
function ProduceArmoryView:onClearCDClick()
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ARMORY)        
	if qid ~= QID_MAX then
		if CCCommonUtilsForLua:isFunOpenByKey("speedup_UI") then--【Awen】新加速
			local view = Drequire("game.speedup.UseSpeedUpView").create(ItemSpdMenu.ItemSpdMenu_Armament, self.buildKey, qid)
			PopupViewController:call("addPopupInView", view)
		else
			local view = UseSpeedToolView:call("create", ItemSpdMenu.ItemSpdMenu_Armament, self.buildKey, qid)
			PopupViewController:call("addPopupInView", view)
		end
	end
end

function ProduceArmoryView:onSpeedCB(Ref)
	local tbl = dictToLuaTable(Ref)
	if nil ~= tbl and tbl.multySpeedType then
		local multySpeedType = tbl.multySpeedType
		if tonumber(multySpeedType) == 1 then
            local tempGoodsStr = ""
            if tbl.tempGoodsStr then
                tempGoodsStr = tbl.tempGoodsStr
            end
			self.ctl:reqQuickMakeArmament(self.armamentInfo.goods_id,self.produceNum,tempGoodsStr)
			self:playSpineAni()
		else
			self.ctl:reqMakeArmament(self.armamentInfo.goods_id,self.produceNum,false)
		end
		self:minusCntProduction(self.produceNum)
	end
end

function ProduceArmoryView:playSpineAni()
	--特效改骨骼动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_armament_training.atlas" 
    local skin_json = rootPath .. "armament_training.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
		then 
		local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
		if animationObj then
			local function removeSelf()
				animationObj:removeFromParent()
			end
			animationObj:setScale(2.0)
			animationObj:setPositionY(38)
			animationObj:setAnimation(0, "animation", false)
			animationObj:registerSpineEventHandler(removeSelf, spEventType.SP_ANIMATION_COMPLETE)
			self.ui.m_particleNode:addChild(animationObj)
		end
	end
end

return ProduceArmoryView