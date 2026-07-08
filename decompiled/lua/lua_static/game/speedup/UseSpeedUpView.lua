--[[
	使用加速道具界面
	2019.6.18   Awen
]]

local UseSpeedUpView = class("UseSpeedUpView", function() return PopupBaseView:create() end)
UseSpeedUpView.__index = UseSpeedUpView

local ITEM_TYPE_QUEUE = 1
local ITEM_TYPE_SPD = 2
local ITEM_TYPE_RES = 3

local TIME_DAY	= 86400
local TIME_HOUR	= 3600
local TIME_MINUTE = 60

local SPE_BUILD_FLAG = 9990001	--集结旗
----------------------------------------- UseSpeedUpCell [Start] ----------------------------------------- 
local UseSpeedUpCell = class("UseSpeedUpCell", function() return cc.Layer:create() end )

function UseSpeedUpCell.create(parent, itemId)
	local ret = UseSpeedUpCell.new()
	Drequire("game.speedup.UseSpeedUpCell_ui"):create(ret)
    ret:initView(parent, itemId)
    return ret
end

function UseSpeedUpCell:initView( parent, itemId )
	-- Dprint('UseSpeedUpView-UseSpeedUpCell:initView', itemId)
	self.v_parent = parent
	self.v_itemId = itemId

	self.ui.m_sprSelect:setVisible(false)
	CCCommonUtilsForLua:createGoodsIcon(tonumber(self.v_itemId), self.ui.m_nodeIcon, CCSize(95, 95) )

	local _tInfo= ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	local _time = tonumber(_tInfo:getProperty("paras")[3]) or 0
	self.ui.m_labelName:setColor(self:getItemColor(_tInfo:getProperty("color")))
	-- Dprint('AwenItemLua:initView', itemId, _tInfo:getProperty("color"))
	if _time >= TIME_DAY then
		self.ui.m_labelName:setString((_time / TIME_DAY)..'d')
	elseif _time >= TIME_HOUR then
		self.ui.m_labelName:setString((_time / TIME_HOUR)..'h')
	elseif _time >= TIME_MINUTE then
		self.ui.m_labelName:setString((_time / TIME_MINUTE)..'m')
	end
	self.ui.m_labelCount:setString(_tInfo:call("getCNT"))
end

function UseSpeedUpCell:getItemColor(color)
	Dprint('UseSpeedUpCell:getItemColor', color)
	if color == 0 then	--WHITE
		return cc.c3b(227, 227, 227)
	elseif color == 1 then	--GREEN
		return cc.c3b(36, 255, 0)
	elseif color == 2 then	--BLUE
		return cc.c3b(69, 153, 248)
	elseif color == 3 then	--PURPLE
		return cc.c3b(246, 0, 255)
	elseif color == 4 then	--ORANGE
		return cc.c3b(255, 138, 0)
	elseif color == 5 then	--GOLDEN
		return cc.c3b(255, 210, 0)
	elseif color == 6 then	--RED
		return cc.c3b(255, 0, 0)
	end
    return cc.c3b(255, 255, 255) --WHITE
end

function UseSpeedUpCell:onEnter()
	-- Dprint('UseSpeedUpView-UseSpeedUpCell:onEnter')
	registerScriptObserver(self, self.onSelect, 'UseSpeedUpCell:onSelect')
	registerScriptObserver(self, self.refresh, 'UseSpeedUpCell:refresh')
end

function UseSpeedUpCell:onExit()
	unregisterScriptObserver(self, 'UseSpeedUpCell:onSelect')
	unregisterScriptObserver(self, 'UseSpeedUpCell:refresh')
end

function UseSpeedUpCell:onBtnClick()
	Dprint('UseSpeedUpView-UseSpeedUpCell:onBtnClick')
	self.v_parent:onSelect(self.v_itemId)
end

function UseSpeedUpCell:refresh()
	local _tInfo= ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	self.ui.m_labelCount:setString(_tInfo:call("getCNT"))
end

function UseSpeedUpCell:onSelect(data)
	local id = tolua.cast(data,"CCInteger"):getValue()
	-- Dprint('UseSpeedUpView-UseSpeedUpCell:onSelect', id, self.v_itemId)
	if self.v_itemId then
		self.ui.m_sprSelect:setVisible(id == self.v_itemId)
	end
end

------------------------------------------ UseSpeedUpView：主界面 Start --------------------------------------------
function UseSpeedUpView.create(type, buildingKey, qid)
	local view = UseSpeedUpView.new()
	Drequire("game.speedup.UseSpeedUpView_ui"):create(view, 1)

	if view:initView(type, buildingKey, qid) == false then
		return nil
	end
  	return view
end

function UseSpeedUpView:initView(type, buildingKey, qid)
	Dprint("UseSpeedUpView:initView",type, buildingKey, qid)
	CCLoadSprite:call("doResourceByCommonIndex", 520, true)
	self.v_type = type
	self.v_buildingKey = buildingKey
	self.v_qid = qid

	-- 默认标题
	self.ui.m_labelTitle:setString(getLang("104903"))--104903=加速
	-- 是否显示立即完成
	self.ui.m_nodeFinish:setVisible(CCCommonUtilsForLua:isFunOpenByKey("use_multy_speed") and CCCommonUtilsForLua:isFunOpenByKey("use_multy_speed_v2") and self:isQuickFinish())
	self.ui.m_tabNode:setVisible(false)

    self.v_qInfo = QueueController:call("getQueueInfoByQid", self.v_qid)
	self.v_totalTime = self.v_qInfo:getProperty("totalTime")
	if self.v_totalTime < 1 then
		self.v_totalTime = 1
	end
    self.v_finishTime = self.v_qInfo:getProperty("finishTime")

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		local _offsetY = 250
		local function setY(node, isAdd)
			if isAdd then
				node:setPositionY(node:getPositionY() + _offsetY)
			else
				node:setPositionY(node:getPositionY() - _offsetY)
			end
		end

		setY(self.ui.m_nodeTop, true)
		setY(self.ui.m_nodeItemTitle, true)
		setY(self.ui.m_nodeItems, true)
		setY(self.ui.m_nodeList)

		local _size = self.ui.m_nodeList:getContentSize()
		self.ui.m_nodeList:setContentSize(cc.size(_size.width, _size.height + _offsetY))
	end

	if self.v_type == ItemSpdMenu.ItemSpdMenu_Soldier or self.v_type == ItemSpdMenu.ItemSpdMenu_JieLv or self.v_type == ItemSpdMenu.ItemSpdMenu_ArmyReform then		-- 造兵
		self:initTrainingArmy("102356")	--102356=部队训练中

		if self.v_type == ItemSpdMenu.ItemSpdMenu_JieLv then
			self:checkJieLvQueue()
		end
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_Heal then		-- 治疗
		self:initCommon("102354")		--102354=伤兵治疗中
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_Trap then		-- 造陷阱
		self:initCommon("102357")		--102357=陷阱建造中
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_Science then	-- 学院科技
		self:initCommon("102355")		--102355=科技研究中
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_City 			-- 城建
		or self.v_type == ItemSpdMenu.ItemSpdMenu_Civ_City		-- 文明堡垒分城城建
		or self.v_type == ItemSpdMenu.ItemSpdMenu_BuildingRemove-- 拆除建筑
		then		
		self:initBuilding()
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_DuanZao then	-- 锻造
		self:initCommon("102373")		--102373=锻造装备中
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_Mate then		-- 造材料
		self:initCommon("111756")		--111756=材料生产中
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_HighTech		-- 贤者之塔科技
		or self.v_type == ItemSpdMenu.ItemSpdMenu_Tactical 		-- 阵法研习
		or self.v_type == ItemSpdMenu.ItemSpdMenu_RaceScience	-- 先祖之魂
		or self.v_type == ItemSpdMenu.ItemSpdMenu_ForeignCiviTech
		then
		self:initCommon()
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_Armament then
		self:initArmament()--军械库
	end

	self:initSliderBar()
	self:initInputBox()

	if CCCommonUtilsForLua:isIosAndroidPad() == false then
		local particle1 = ParticleController:call("createParticle", "jiasu_fireworks")
		self.ui.m_nodePartical:addChild(particle1)
		
		local particle2 = ParticleController:call("createParticle", "jiasu_star")
		self.ui.m_nodePartical:addChild(particle2)
	end

	-- 如果当前有引导并且不是3919800，显示提示
	self.ui.m_nodeTip:setVisible(false)
	return true
end

--戒律大厅两个造兵队列 (13兵 | 14兵)
function UseSpeedUpView:checkJieLvQueue()
	local qid13 = QueueController:call("getMinTimeQidByType", QueueType.TYPE_NEWARMY)
	local qid14 = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ANGLE_ARMY_TRAIN)
	if qid13 ~= QID_MAX and qid14 ~= QID_MAX then
		self.ui.m_tabNode:setVisible(true)
		self.ui.m_btnTab1:setEnabled(false)
	end

	if qid13 ~= QID_MAX then
		CCLoadSprite:call("loadDynamicResourceByName", "glory6")
	end

	if qid14 ~= QID_MAX then
		CCLoadSprite:call("loadDynamicResourceByName", "AngelArmy")
	end
end

function UseSpeedUpView:onClickTab1()
	self:changeTab(QueueType.TYPE_NEWARMY)
	self.ui.m_btnTab1:setEnabled(false)
	self.ui.m_btnTab2:setEnabled(true)
end

function UseSpeedUpView:onClickTab2()
	self:changeTab(QueueType.TYPE_ANGLE_ARMY_TRAIN)
	self.ui.m_btnTab1:setEnabled(true)
	self.ui.m_btnTab2:setEnabled(false)
end

function UseSpeedUpView:changeTab(queueType)
	self.v_qid = QueueController:call("getMinTimeQidByType", queueType)
	self.v_qInfo = QueueController:call("getQueueInfoByQid", self.v_qid)
	self.v_totalTime = self.v_qInfo:getProperty("totalTime")
	if self.v_totalTime < 1 then
		self.v_totalTime = 1
	end
    self.v_finishTime = self.v_qInfo:getProperty("finishTime")
	self:initItems()
	self:initTrainingArmy()
	self:refresh()
end

-- 是否支持立即完成
function UseSpeedUpView:isQuickFinish()
	return self.v_type == ItemSpdMenu.ItemSpdMenu_Soldier
		or self.v_type == ItemSpdMenu.ItemSpdMenu_Heal
		or self.v_type == ItemSpdMenu.ItemSpdMenu_Trap
		or self.v_type == ItemSpdMenu.ItemSpdMenu_Science
		or self.v_type == ItemSpdMenu.ItemSpdMenu_City
		or self.v_type == ItemSpdMenu.ItemSpdMenu_HighTech
		or self.v_type == ItemSpdMenu.ItemSpdMenu_JieLv
		or self.v_type == ItemSpdMenu.ItemSpdMenu_Tactical
		or self.v_type == ItemSpdMenu.ItemSpdMenu_DuanZao	--【Awen】锻造
		or self.v_type == ItemSpdMenu.ItemSpdMenu_RaceScience 	--【Awen】先祖之魂
		or self.v_type == ItemSpdMenu.ItemSpdMenu_Armament
		or self.v_type == ItemSpdMenu.ItemSpdMenu_ArmyReform
		or self.v_type == ItemSpdMenu.ItemSpdMenu_ForeignCiviTech
end

-- 初始化训兵
function UseSpeedUpView:initTrainingArmy(title)
	-- 标题
	if string.isNilOrEmpty(title) == false then
		self.ui.m_labelTitle:setString(getLang(title))
	end
	-- 士兵图
	local _armyId = self.v_qInfo:getProperty("itemId")
	local _armyInfo = GlobalData:call("getArmyInfoById", tostring(_armyId))
	self:initImage(_armyInfo:call("getBodyIcon"))
end

--初始化军械库
function UseSpeedUpView:initArmament()
	local itemId = self.v_qInfo:getProperty("itemId")
	local iconName = CCCommonUtilsForLua:getPropByIdGroup("goods",tostring(itemId),"icon")..".png"
	self:initImage(iconName)
end

-- 初始化通用
function UseSpeedUpView:initCommon(title)
	if string.isNilOrEmpty(title) == false then
		self.ui.m_labelTitle:setString(getLang(title))
	end
	self:setBuildingImg()
end

-- 初始化建筑
function UseSpeedUpView:initBuilding()
	Dprint('UseSpeedUpView:initBuilding',self.v_buildingKey)
	local _buildInfo = FunBuildController:call("getInstance"):getProperty("curBuildsInfo")[self.v_buildingKey]
	if _buildInfo then
		-- 标题
		if _buildInfo:getProperty('state') == FUN_BUILD_UPING then
			self.ui.m_labelTitle:setString(getLang("102353"))--102353=建筑升级中
		else
			self.ui.m_labelTitle:setString(getLang("102352"))--102352=建筑建造中
		end

		-- 建筑图标
		local _buildId = math.floor(atoi(self.v_buildingKey) / 1000)
		if _buildId ~= 400000 and _buildId ~= 419000 then 
			local _buildFrameName = string.format('%s_%d.png', _buildInfo:getProperty('pic'), GlobalData:call("shared"):getProperty("contryResType"))
			self:initImage(_buildFrameName)
		end

		self.ui.m_nodeTipTime:setPositionX(self.ui.m_nodeTipTime:getPositionX() - 100)
	end	
end

-- 设置建筑图标
function UseSpeedUpView:setBuildingImg()
	if CCCommonUtilsForLua:isIosAndroidPad() == false then
		local _buildInfo = FunBuildController:call("getInstance"):getProperty("curBuildsInfo")[self.v_buildingKey]
		if _buildInfo then
			local _buildFrameName = string.format('%s_%d.png', _buildInfo:getProperty('pic'), GlobalData:call("shared"):getProperty("contryResType"))
			self:initImage(_buildFrameName)
		else
			local _ccbiURL = nil
			local _scale = 1
			local _offsetX = 0
			if self.v_buildingKey == SPE_BUILD_FLAG then	--集结旗
				_ccbiURL = "military_flag"
				_scale = 0.8
			elseif self.v_buildingKey == SPE_BUILD_PRESTIGE then	--文明圣殿
				_ccbiURL = CivilizationController:getBuildingCCBName()
				_scale = 0.75
				_offsetX = -120
			end
			if _ccbiURL then
				Dprint('UseSpeedUpView:setBuildingImg _ccbiURL', _ccbiURL)
				local nodeccb = CCBReaderLoad(_ccbiURL, cc.CCBProxy:create(), self)
				if nodeccb == nil then
					print("loadccb AncestralTrialHelpTableTitle error -->".._ccbiURL)
					return
				end

				self.ui.m_nodeIcon:removeAllChildren()
				self.ui.m_nodeIcon:addChild(nodeccb)
				self.ui.m_nodeIcon:setScale(_scale)
				self.ui.m_nodeIcon:setPositionX(self.ui.m_nodeIcon:getPositionX() + _offsetX)
			end
		end
	end
end

-- 
function UseSpeedUpView:initImage( imgName )
	Dprint('UseSpeedUpView:initImage', imgName)
	self.ui.m_nodeIcon:removeAllChildren()
	
	if CCCommonUtilsForLua:isIosAndroidPad() == false then
		local _imgFrame = CCLoadSprite:call("getSF", imgName)
		if _imgFrame then
			local _imgSpr = CCLoadSprite:createSprite(imgName)
			_imgSpr:setAnchorPoint(cc.p(0.5, 0))
			CCCommonUtilsForLua:call('setSpriteMaxSize',_imgSpr, 280, true)
			self.ui.m_nodeIcon:addChild(_imgSpr)
		end
	end	
end
-- --------------------------------------------------------------------
-- 初始化道具列表
function UseSpeedUpView:initItems()
	self.v_itemShowData = {}	

	local _itemList = ToolController:call("getInstance"):getProperty("m_typeTools")[ITEM_TYPE_SPD]
	for k, v in pairs(_itemList or {}) do
		local _tInfo= ToolController:call("getToolInfoByIdForLua", v)
		local _type2 = _tInfo:getProperty("type2")
		-- Dprint('UseSpeedUpView:initItems', k, v, _type2, _tInfo:call("getCNT"))	
		if _tInfo:call("getCNT") > 0 then
			if _type2 == self.v_type 
				or _type2 == ItemSpdMenu.ItemSpdMenu_ALL 
				or (self.v_type==ItemSpdMenu.ItemSpdMenu_Civ_City and _type2 == ItemSpdMenu.ItemSpdMenu_City) 
				or (_type2 == 3 and self.v_type == ItemSpdMenu.ItemSpdMenu_JieLv) 
				or (_type2 == 3 and self.v_type == ItemSpdMenu.ItemSpdMenu_Armament)
				or (_type2 == 19 and self.v_type == ItemSpdMenu.ItemSpdMenu_ForeignCiviTech) then
				table.insert(self.v_itemShowData, v)
            end
        end
	end

	-- 排序
	table.sort(self.v_itemShowData, function (a, b)
		local _aInfo = ToolController:call("getToolInfoByIdForLua", a)
		local _bInfo = ToolController:call("getToolInfoByIdForLua", b)

		local _aType = _aInfo:getProperty("type2")
		local _bType = _bInfo:getProperty("type2")
		if _aType ~= _bType then
			return _bType == ItemSpdMenu.ItemSpdMenu_ALL
		else
			local _aTime = tonumber(_aInfo:getProperty("paras")[3]) or 0
			local _bTime = tonumber(_bInfo:getProperty("paras")[3]) or 0
			return (_aTime > _bTime)
		end
		return false
	end)

	-- 查找最短时间道具
	self.v_itemMinTime = nil
	for i, v in ipairs(self.v_itemShowData or {}) do
		local _info = ToolController:call("getToolInfoByIdForLua", v)
		local _itemTime = atoi(_info:getProperty("paras")[3])
		if self.v_itemMinTime == nil or self.v_itemMinTime > _itemTime then
			self.v_itemMinTime = _itemTime
		end
	end
	Dprint('UseSpeedUpView:initItems', self.v_itemMinTime)

	-- 创建表格
	self.ui.m_nodeList:removeAllChildren()
    local _scrollView = cc.ScrollView:create()
    local _viewSize = self.ui.m_nodeList:getContentSize()
    _scrollView:setViewSize(_viewSize)
    _scrollView:setPosition(CCPoint(0,0))
    _scrollView:setScale(1.0)
    _scrollView:ignoreAnchorPointForPosition(true)
    _scrollView:setDirection(1)
    _scrollView:setClippingToBounds(true)
    _scrollView:setBounceable(true)
	self.ui.m_nodeList:addChild(_scrollView)
	
	local _cellHeight = 0
    local _mainNode = cc.Node:create()
	for i = 1, #self.v_itemShowData do
		local _cell = UseSpeedUpCell.create(self, self.v_itemShowData[i])
		local _size = _cell.ui.m_root:getContentSize()
		_cellHeight = _size.height
		_cell:setPosition(cc.p((i - 1) % 5 * _size.width, math.floor((i - 1) / 5) * -_size.height))
		_mainNode:addChild(_cell)
	end
	
	_scrollView:addChild(_mainNode)
	local _height = math.ceil(#self.v_itemShowData / 5) * _cellHeight
    _mainNode:setPosition(cc.p(0, _height))
	_scrollView:setContentSize(cc.size(_viewSize.width, _height))
	-- Dprint('UseSpeedUpView:initItems _height', _height)
	_scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))
	
	self:onAutoSelect()
end

-- 初始化滑动条
function UseSpeedUpView:initSliderBar()
	local sliderW = 260
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
	m_sliderBg:setInsetBottom(5)
    m_sliderBg:setInsetLeft(5)
    m_sliderBg:setInsetRight(5)
    m_sliderBg:setInsetTop(5)
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(sliderW/2, 25))
    m_sliderBg:setContentSize(CCSize(sliderW,24))

    local proSp = CCLoadSprite:call("createSprite","pro_soldier_jindutiao2.png")
    local thuSp = CCLoadSprite:call("createSprite","huadongtiao1.png")

    self.m_slider = CCSliderBar:call("createSlider",m_sliderBg, proSp, thuSp)
    self.m_slider:setMinimumValue(0.0)
	self.m_slider:setMaximumValue(1.0)
	self.m_slider:call("setProgressScaleX", sliderW/proSp:getContentSize().width)
	self.m_slider:setTag(1)
	self.m_slider:call("setLimitMoveValueEx", 20)
	self.ui.m_nodeSlider:addChild(self.m_slider)
	local function valueChanged(pSender)
        self:callbackSlider()
    end
    self.m_slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
end

-- 滑动条回调
function UseSpeedUpView:callbackSlider()
	if self.m_invalideSlider then
		self.m_invalideSlider = false
		return
	end

	local _info = ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	if _info == nil then return end

	local _itemCount = _info:call("getCNT")
	local _percent = self.m_slider:getValue()
	-- 改成 四舍五入，以减少 百分比 和 绝对值 转换过程中的精度损失
	local _count = math.floor(_percent * _itemCount + 0.5)
	if (_count <= 0 and _itemCount <= 0) then
		_count =  1
		self.m_invalideSlider = true
		self.m_slider:setValue(1)
	elseif (_count < 1 and _itemCount > 0) then
		self.m_invalideSlider = true
		local value = 1.0 / _itemCount
		self.m_slider:setValue(value)
		_count = 1
	end
	self:refreshCount(_count) 
end

-- 初始化输入框
function UseSpeedUpView:initInputBox()
	local _inputSize = self.ui.m_nodeInput:getContentSize();
	local _inputPic = CCLoadSprite:call("createScale9Sprite", "num_text_bg.png")
    _inputPic:setContentSize(_inputSize)
    _inputPic:setInsetBottom(1)
    _inputPic:setInsetTop(1)
    _inputPic:setInsetRight(1)
    _inputPic:setInsetLeft(1)
    self.m_inputBox = CCEditBox:create(_inputSize,_inputPic)
    self.m_inputBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_inputBox:setText("0")
    self.m_inputBox:setMaxLength(30)
    self.m_inputBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_inputBox:setPosition(ccp(_inputSize.width/2, _inputSize.height/2))
    self.m_inputBox:setFontColor(cc.c3b(255, 255, 255))
	self.ui.m_nodeInput:addChild(self.m_inputBox)
	
	local function editCB (strEventName,pSender)  
		Dprint('UseSpeedUpView:initInputBox', self.m_inputBox:getText())
		local _value = tonumber(self.m_inputBox:getText()) or 1
		self.m_inputBox:setText(_value)
		local _info = ToolController:call("getToolInfoByIdForLua", self.v_itemId)
		if _info then
			local _itemCount = _info:call("getCNT")
			local _percent = _value / _itemCount
			self.m_slider:setValue(_percent)
		end
    end
    self.m_inputBox:registerScriptEditBoxHandler(editCB) 
end

-- 刷新倒计时
function UseSpeedUpView:refresh( )
    self.v_finishTime = self.v_qInfo:getProperty("finishTime")
	self.v_curTime = self.v_finishTime - getWorldTime()
	-- Dprint('UseSpeedUpView:refresh', self.v_totalTime, self.v_curTime)
    if self.v_curTime >= 0 then
        local _process = self.v_curTime / self.v_totalTime
		_process = math.min(math.max(_process, 0), 1)
        self.ui.m_processBar:setScaleX(1 - _process)
		self.ui.m_labelTime:setString(CC_SECTOA(self.v_curTime))
		
		-- 计算金币
		local _qType = self.v_qInfo:getProperty("type")
		self.v_goldCount = CCCommonUtilsForLua:call("getGoldByTime", self.v_curTime, _qType)
		-- Dprint('UseSpeedUpView:refresh', _qType, QueueType.TYPE_BUILDING, self.v_curTime, GlobalData:call("shared"):getProperty("freeSpdT"))
		if _qType == QueueType.TYPE_BUILDING then
			if self.v_curTime <= GlobalData:call("shared"):getProperty("freeSpdT") then
				self.ui.m_nodeCount:setVisible(false)
				self.ui.m_nodeTipTime:setVisible(false)
				
				-- 114213=免费
				self.ui.m_labelGold:setString(getLang("114213"))
				CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUse, getLang("114213"))
				return
			end
		end
		self.ui.m_labelGold:setString(self.v_goldCount)
	else
		if self.v_scheduleId then
			self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		end
        PopupViewController:call("goBackPopupView")
	end
end

-- 刷新底部
function UseSpeedUpView:refreshCount(count)
	self.m_inputBox:setText(count)

	local _info = ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	if _info then
		local _time = tonumber(_info:getProperty("paras")[3]) or 0
		if self.v_type == ItemSpdMenu.ItemSpdMenu_City 
		or self.v_type == ItemSpdMenu.ItemSpdMenu_Civ_City 
		or self.v_type == ItemSpdMenu.ItemSpdMenu_BuildingRemove
		then	--城建
			-- 101090=加速时间：{0}（免费时间：{1}）
			self.ui.m_labelAccTime:setString(getLang("101090", CC_SECTOA(_time * count), CC_SECTOA(GlobalData:call("shared"):getProperty("freeSpdT"))))
		else
			-- 102457=加速时间：
			self.ui.m_labelAccTime:setString(getLang("102457") .. CC_SECTOA(_time * count))
		end
	end
end

function UseSpeedUpView:onEnter()
	registerScriptObserver(self, self.initItems, 'msg_queue_time_update')
	registerScriptObserver(self, self.initItems, 'msg_queue_remove')
	registerScriptObserver(self, self.initItems, 'CivFortress2MainView:refresh')
	Dprint('UseSpeedUpView:onEnter')
	self:refresh()
	self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:refresh() end, 1, false)

	self:initItems()
end

function UseSpeedUpView:onExit(  )
	Dprint('UseSpeedUpView:onExit')
	unregisterScriptObserver(self, 'msg_queue_time_update')
	unregisterScriptObserver(self, 'msg_queue_remove')
	unregisterScriptObserver(self, 'CivFortress2MainView:refresh')

	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
end

-- 自动选择
function UseSpeedUpView:onAutoSelect()
    self.v_finishTime = self.v_qInfo:getProperty("finishTime")
	local _curTime = self.v_finishTime - getWorldTime()
	Dprint('UseSpeedUpView:onAutoSelect', self.v_finishTime, _curTime, self.v_itemMinTime)

	-- 如果加建筑队列，并且剩余时间小于免费时间，发送完成队列的消息
	if self.v_type == ItemSpdMenu.ItemSpdMenu_City 
	or self.v_type == ItemSpdMenu.ItemSpdMenu_Civ_City
	or self.v_type == ItemSpdMenu.ItemSpdMenu_BuildingRemove
	then
		_curTime = _curTime - GlobalData:call("shared"):getProperty("freeSpdT")
		Dprint('UseSpeedUpView:onAutoSelect _curTime', _curTime, GlobalData:call("shared"):getProperty("freeSpdT"))
		if _curTime <= 0 then
			PopupViewController:call("goBackPopupView")	
			FunBuildController:call("costCD", self.v_buildingKey, "", 0, 0)
			return
		end
	end

	self.m_slider:setValue(0)
	self.ui.m_btnGold:setEnabled(true)
	if self.v_itemShowData and #self.v_itemShowData > 0 then
		self.ui.m_btnUse:setEnabled(true)

		local _isFind = false
		for i, v in ipairs(self.v_itemShowData or {}) do
			local _info = ToolController:call("getToolInfoByIdForLua", v)
			if _info then
				local _itemCount = _info:call("getCNT")
				local _time = atoi(_info:getProperty("paras")[3])
				if _itemCount > 0 and _time > 0 and _curTime > _time then
					Dprint('UseSpeedUpView:onAutoSelect', _time, self.v_itemMinTime, _curTime, math.ceil(_curTime / _time), math.floor(_curTime / _time))
					if _time == self.v_itemMinTime then
						self:onSelect(v, math.ceil(_curTime / _time))
					else
						self:onSelect(v, math.floor(_curTime / _time))
					end
					_isFind = true
					break
				end
			end
		end
		if _isFind == false then
			self:onSelect(self.v_itemShowData[#self.v_itemShowData], 1)
		end
	else
		self.ui.m_btnUse:setEnabled(false)
	end
end

-- 选择道具
function UseSpeedUpView:onSelect(itemId, itemUseCount)
	Dprint('UseSpeedUpView:onSelect', itemId, itemUseCount)
	CCSafeNotificationCenter:postNotification("UseSpeedUpCell:onSelect", CCInteger:create(itemId))
	self.v_itemId = 0
	local _info = ToolController:call("getToolInfoByIdForLua", itemId)
	if _info then
		local _itemCount = _info:call("getCNT")
		if _itemCount > 0 then
			self.v_itemId = itemId
			if itemUseCount == nil then
				local _curTime = self.v_finishTime - getWorldTime()
				if (self.v_type == ItemSpdMenu.ItemSpdMenu_City or self.v_type == ItemSpdMenu.ItemSpdMenu_Civ_City) then
					_curTime = _curTime - GlobalData:call("shared"):getProperty("freeSpdT")
				end
				local _time = tonumber(_info:getProperty("paras")[3]) or 0
				if _time > 0 and _curTime > _time then
					if _time == self.v_itemMinTime then
						itemUseCount = math.ceil(_curTime / _time)
					else
						itemUseCount = math.floor(_curTime / _time)
					end
				end
			end
			if itemUseCount == nil then
				itemUseCount = 1
			end
			
			self.m_slider:setValue(itemUseCount / _itemCount)
		end
	end
end

-- 点击减号
function UseSpeedUpView:onClickBtnSub()
	local _info = ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	if _info then
		local _itemCount = _info:call("getCNT")
		if _itemCount > 0 then
			local _count = math.floor(self.m_slider:getValue() * _itemCount + 0.5)
			_count = _count - 1
			_count = math.max(1, _count)
		
			local percent = _count / _itemCount
			self.m_slider:setValue(percent)
		end
	end
end

-- 点击加号
function UseSpeedUpView:onClickBtnAdd()
	local _info = ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	if _info then
		local _itemCount = _info:call("getCNT")
		if _itemCount > 0 then
			local _count = math.floor(self.m_slider:getValue() * _itemCount + 0.5)
			_count = _count + 1
		
			local percent = _count / _itemCount
			self.m_slider:setValue(percent)
		end
	end
end

-- 点击使用
function UseSpeedUpView:onClickBtnUse()
	self.v_finishTime = self.v_qInfo:getProperty("finishTime")
	local _curTime = self.v_finishTime - getWorldTime()
	local _freeTime = 0
	if self.v_type == ItemSpdMenu.ItemSpdMenu_City 
	or self.v_type == ItemSpdMenu.ItemSpdMenu_Civ_City 
	or self.v_type == ItemSpdMenu.ItemSpdMenu_BuildingRemove
	then
		_freeTime = GlobalData:call("shared"):getProperty("freeSpdT")
		if _curTime < _freeTime then
			PopupViewController:call("goBackPopupView")	
			FunBuildController:call("costCD", self.v_buildingKey, "", 0, 0)
			return
		end
	end
	
	local _itemUseCount = tonumber(self.m_inputBox:getText()) or 0
	if _itemUseCount == 0 or self.v_itemId == 0 then
		Dprint('UseSpeedUpView:onClickBtnUse [error]', _itemUseCount, self.v_itemId)
		return
	end

	local _info = ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	if _info then
		local _itemTime = tonumber(_info:getProperty("paras")[3]) or 0
		local _addTime = _itemTime * _itemUseCount

		local function confirmFunc()
			Dprint('UseSpeedUpView:onClickBtnUse-confirmFunc')

			self.ui.m_btnUse:setEnabled(false)
			self.ui.m_btnGold:setEnabled(false)

			local _buildMap = FunBuildController:call("getInstance"):getProperty("curBuildsInfo")
			local _buildInfo = _buildMap[self.v_buildingKey]
		
			local addTip = _info:call("getName") .. "x" .. _itemUseCount
			if _buildInfo == nil or _buildInfo:getProperty("state") == FUN_BUILD_NORMAL then
				QueueController:call("startCCDQueue", self.v_qid, CC_ITOA(self.v_itemId), false, 0, "", 1, "", _itemUseCount)

				local _itemCount = _info:call("getCNT")
				_info:call("setCNT", _itemCount - _itemUseCount)

				-- 104909={0}生效！
				CCCommonUtilsForLua:call("flyHintWithDefault",CCCommonUtilsForLua:call("getIcon", tostring(self.v_itemId)), "", getLang("104909", addTip))
			else
				if FunBuildController:call("costCD", self.v_buildingKey, tostring(self.v_itemId),0, _itemUseCount) then
					CCCommonUtilsForLua:call("flyHintWithDefault",CCCommonUtilsForLua:call("getIcon", tostring(self.v_itemId)), "", getLang("104909", addTip))
				end
			end
		end
		local _limitTime = ToolController:call("getInstance"):getProperty("maxLimitTime")
		Dprint('UseSpeedUpView:onClickBtnUse _limitTime', _limitTime)
		if _addTime + _freeTime - _curTime > _limitTime then
			-- 101036=领主大人，您选择加速的时间远远大于计时器中的剩余时间，确认是否使用？
			YesNoDialog:show(getLang("101036"), confirmFunc)
		else
			confirmFunc()
		end
	end
end

-- 点击金币加速
function UseSpeedUpView:onClickBtnGold()
	if (self.v_type == ItemSpdMenu.ItemSpdMenu_City 
	or self.v_type == ItemSpdMenu.ItemSpdMenu_Civ_City
	or self.v_type == ItemSpdMenu.ItemSpdMenu_BuildingRemove
	) and self.v_curTime <= GlobalData:call("shared"):getProperty("freeSpdT") then
		PopupViewController:call("goBackPopupView")	
		FunBuildController:call("costCD", self.v_buildingKey, "", 0, 0)
		return
	end
	
	local function confirmFunc()
		Dprint('UseSpeedUpView:onClickBtnGold-confirmFunc')
		local _buildMap = FunBuildController:call("getInstance"):getProperty("curBuildsInfo")
		local _buildInfo = _buildMap[self.v_buildingKey]
	
		if _buildInfo == nil or _buildInfo:getProperty("state") == FUN_BUILD_NORMAL or self.v_type == ItemSpdMenu.ItemSpdMenu_Civ_City then
			local gold = CCCommonUtilsForLua:call("getGoldByTime", tmpTime)
			if self.v_goldCount <= GlobalData:call("getPlayerInfo"):getProperty("gold") then
				if self.v_type == ItemSpdMenu.ItemSpdMenu_Civ_City then
					QueueController:call("startCCDQueue", self.v_qid, "", false, 1, "", 1)
				else
					QueueController:call("startCCDQueue", self.v_qid, "", false, self.v_goldCount,"",1)
				end
				PopupViewController:call("goBackPopupView")	
			else
				YesNoDialog:call("gotoPayTips")
			end
		else
			FunBuildController:call("getInstance"):call("costCD", self.v_buildingKey, "", self.v_goldCount)
			PopupViewController:call("goBackPopupView")	
		end
	end

	-- 102283=领主大人，只需花费少量金币即可完成当前队列！
	-- 104903=加速
	YesNoDialog:call("showTime", getLang("102283"), cc.CallFunc:create(confirmFunc), self.v_curTime, getLang("104903"))
end

-- 立即完成
function UseSpeedUpView:onClickBtnQuickFinish()
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    local _multyType = 0
	if self.v_type == 7 or self.v_type == ItemSpdMenu.ItemSpdMenu_Civ_City then
		_multyType = 0
	elseif self.v_type == 6 then
		_multyType = 1
	elseif self.v_type == 11 then
		_multyType = 2
	elseif self.v_type == 4 then
		_multyType = 3
	elseif self.v_type == 5 then
		_multyType = 4
	elseif self.v_type == 3 or self.v_type == 12 then
		_multyType = 5
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_Tactical then	--阵法研习加速
		_multyType = 8
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_DuanZao then	--【Awen】锻造
		_multyType = 9
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_RaceScience then	--【Awen】先祖之魂
		_multyType = 10
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_Armament then --军械库
		_multyType = 12
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_ArmyReform then --士兵改造
		_multyType = 13
	elseif self.v_type == ItemSpdMenu.ItemSpdMenu_ForeignCiviTech then	--外来文明科技
		_multyType = 14
	end

	self.v_finishTime = self.v_qInfo:getProperty("finishTime")
	self.v_curTime = self.v_finishTime - getWorldTime()
    if canMultyGoodsContainTime(_multyType, self.v_curTime) then
		local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(_multyType, self.v_curTime, self.v_qid)
		PopupViewController:addPopupView(view)
	else
		local itemId = "QueueSpeedUP_" .. self.v_type
		if self.v_type == ItemSpdMenu.ItemSpdMenu_DuanZao then	--【Awen】由于QueueSpeedUP_8已经被占用，锻造改用QueueSpeedUP_18
			itemId = "QueueSpeedUP_18"
		end
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		local view = ItemGetMethodView:create(itemId)
		PopupViewController:call("addPopupView", view)
	end
end

-- 引导
function UseSpeedUpView:getGuideNode( key )
	Dprint("HeroLuckDrawRewardHeroView:getGuideNode", key)
	if key == 'LUA_speedup_use' then
		return self.ui.m_btnUse
	end
end

return UseSpeedUpView