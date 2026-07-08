--@Description: 道具加速界面(非队列)
--@Author: HanXiaoQiang
--@Date: 2019-07-17 10:53:09
local ExtensionSpeedUpView = class("ExtensionSpeedUpView",function ( )
    return PopupBaseView:create()
end)
ExtensionSpeedUpView.__index = ExtensionSpeedUpView

function ExtensionSpeedUpView:create(type,buildUid,startTime,finishTime)
    local view = ExtensionSpeedUpView.new()
    Drequire("game.buildExtension.ExtensionSpeedUpView_ui"):create(view,1)
    if view:initView(type,buildUid,startTime,finishTime) then
        return view
    end
end

local ITEM_TYPE_SPD = 2
local SPE_BUILD_FLAG = 9990001	--集结旗
local ExtensionSpeedUpCell = Drequire("game.buildExtension.ExtensionSpeedUpCell")
------------------------------------------ ExtensionSpeedUpView：主界面 Start --------------------------------------------
function ExtensionSpeedUpView:initView(type,buildUid,startTime,finishTime)
	Dprint("hxq ExtensionSpeedUpView:initView",finishTime)
	self.v_type = type
	self.buildUid = buildUid
	
	local buildInfo = FunBuildController:call("getFunBuildInfoByUuid", buildUid)
	if buildInfo then
		self.v_buildingKey = tostring(buildInfo:getProperty("itemId"))
	else
		return false
	end
	
	-- 默认标题
	self.ui.m_labelTitle:setString(getLang("104903"))--104903=加速
	-- 是否显示立即完成
	self.ui.m_nodeFinish:setVisible(CCCommonUtilsForLua:isFunOpenByKey("use_multy_speed") and CCCommonUtilsForLua:isFunOpenByKey("use_multy_speed_v2") and self:isQuickFinish())

	self:initCommon()
	self:initSliderBar()
	self:initInputBox()

	local particle1 = ParticleController:call("createParticle", "jiasu_fireworks")
	self.ui.m_nodePartical:addChild(particle1)
	
	local particle2 = ParticleController:call("createParticle", "jiasu_star")
	self.ui.m_nodePartical:addChild(particle2)
    
	return true
end

-- 是否支持立即完成
function ExtensionSpeedUpView:isQuickFinish()
	return true
end

-- 初始化通用
function ExtensionSpeedUpView:initCommon(title)
	if string.isNilOrEmpty(title) == false then
		self.ui.m_labelTitle:setString(getLang(title))
	end
	self:setBuildingImg()
end

-- 设置建筑图标
function ExtensionSpeedUpView:setBuildingImg()
	local _buildInfo = DataController.ExtensionDataController:getExtensionInfoByIdType(self.v_buildingKey,self.v_type)
	if _buildInfo then
		_buildFrameName = _buildInfo:getProperty("icon")..".png"
		self:initImage(_buildFrameName)
	else
		local _ccbiURL = nil
		local _scale = 1
		_ccbiURL = "military_flag"
		_scale = 0.8
		Dprint('ExtensionSpeedUpView:setBuildingImg _ccbiURL', _ccbiURL)
		local nodeccb = CCBReaderLoad(_ccbiURL, cc.CCBProxy:create(), self)
		if nodeccb == nil then
			-- print("loadccb AncestralTrialHelpTableTitle error -->".._ccbiURL)
			return
		end

		self.ui.m_nodeIcon:removeAllChildren()
		self.ui.m_nodeIcon:addChild(nodeccb)
		self.ui.m_nodeIcon:setScale(_scale)
	end
end


function ExtensionSpeedUpView:initImage( imgName )
	Dprint('ExtensionSpeedUpView:initImage', imgName)
	self.ui.m_nodeIcon:removeAllChildren()

	local _imgFrame = CCLoadSprite:call("getSF", imgName)
	if _imgFrame then
		local _imgSpr = CCLoadSprite:createSprite(imgName)
		_imgSpr:setAnchorPoint(cc.p(0.5, 0))
		CCCommonUtilsForLua:call('setSpriteMaxSize',_imgSpr, 280, true)
		self.ui.m_nodeIcon:addChild(_imgSpr)
	end
end
----------------------------------------------------------------------
-- 初始化道具列表
function ExtensionSpeedUpView:initItems()
	local info = DataController.ExtensionDataController:getExtensionInfoByIdType(self.v_buildingKey,self.v_type)
	self.v_startTime = tonumber(info:getProperty("startTime"))/1000 or 0
	self.v_finishTime = tonumber(info:getProperty("completeTime"))/1000 or 0
	if(self.v_finishTime == 0) then
		if self.v_scheduleId then
			self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		end
		PopupViewController:call("goBackPopupView")
	end
	self.v_itemShowData = {}
	local _itemList = ToolController:call("getInstance"):getProperty("m_typeTools")[ITEM_TYPE_SPD]
	for k, v in pairs(_itemList or {}) do
		local _tInfo= ToolController:call("getToolInfoByIdForLua", v)
		local _type2 = _tInfo:getProperty("type2")	
		if _tInfo:call("getCNT") > 0 then
			if _type2 == ItemSpdMenu.ItemSpdMenu_City or _type2 == ItemSpdMenu.ItemSpdMenu_ALL then --城建加速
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
	Dprint('ExtensionSpeedUpView:initItems', self.v_itemMinTime)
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
		local _cell = ExtensionSpeedUpCell.create(self, self.v_itemShowData[i])
		local _size = _cell.ui.m_root:getContentSize()
		_cellHeight = _size.height
		_cell:setPosition(cc.p((i - 1) % 5 * _size.width, math.floor((i - 1) / 5) * -_size.height))
		_mainNode:addChild(_cell)
	end
	
	_scrollView:addChild(_mainNode)
	local _height = math.ceil(#self.v_itemShowData / 5) * _cellHeight
    _mainNode:setPosition(cc.p(0, _height))
	_scrollView:setContentSize(cc.size(_viewSize.width, _height))
	-- Dprint('ExtensionSpeedUpView:initItems _height', _height)
	_scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))
	
	self:onAutoSelect()
end

-- 初始化滑动条
function ExtensionSpeedUpView:initSliderBar()
	local sliderW = 260
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
	m_sliderBg:setInsetBottom(5)
    m_sliderBg:setInsetLeft(5)
    m_sliderBg:setInsetRight(5)
    m_sliderBg:setInsetTop(5)
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(sliderW/2, 25))
    m_sliderBg:setContentSize(CCSize(sliderW,18))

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
function ExtensionSpeedUpView:callbackSlider()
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
function ExtensionSpeedUpView:initInputBox()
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
		Dprint('ExtensionSpeedUpView:initInputBox', self.m_inputBox:getText())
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
function ExtensionSpeedUpView:refresh( )
	self.v_curTime = self.v_finishTime - getTimeStamp()
	self.v_totalTime = self.v_finishTime - self.v_startTime
	Dprint('ExtensionSpeedUpView:refresh', self.v_totalTime, self.v_curTime)
    if self.v_curTime >= 0 then
        local _process = self.v_curTime / self.v_totalTime
		_process = math.min(math.max(_process, 0), 1)
        self.ui.m_processBar:setScaleX(1 - _process)
		self.ui.m_labelTime:setString(CC_SECTOA(self.v_curTime))
		
		-- 计算金币
		self.v_goldCount = CCCommonUtilsForLua:call("getGoldByTime", self.v_curTime)
		self.ui.m_labelGold:setString(self.v_goldCount)
	else
		if self.v_scheduleId then
			self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		end
        PopupViewController:call("goBackPopupView")
	end
end

-- 刷新底部
function ExtensionSpeedUpView:refreshCount(count)
	self.m_inputBox:setText(count)
	local _info = ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	if _info then
		local _time = tonumber(_info:getProperty("paras")[3]) or 0
		if self.v_type == ItemSpdMenu.ItemSpdMenu_City or self.v_type == ItemSpdMenu.ItemSpdMenu_Civ_City then			--城建
			-- 101090=加速时间：{0}（免费时间：{1}）
			self.ui.m_labelAccTime:setString(getLang("101090", CC_SECTOA(_time * count), CC_SECTOA(GlobalData:call("shared"):getProperty("freeSpdT"))))
		else
			-- 102457=加速时间：
			self.ui.m_labelAccTime:setString(getLang("102457") .. CC_SECTOA(_time * count))
		end
	end
end

function ExtensionSpeedUpView:onEnter()
	registerScriptObserver(self, self.initItems, 'msg.extension.time.update')
	registerScriptObserver(self,self.useMultySpeedFunBack,"useMultySpeed_Extension")
	Dprint('ExtensionSpeedUpView:onEnter')
	self:initItems()
	self:refresh()
	self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:refresh() end, 1, false)
end

function ExtensionSpeedUpView:onExit(  )
	Dprint('ExtensionSpeedUpView:onExit')
	unregisterScriptObserver(self, 'msg.extension.time.update')
	unregisterScriptObserver(self, "useMultySpeed_Extension")
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
end

-- 自动选择
function ExtensionSpeedUpView:onAutoSelect()
	local _curTime = self.v_finishTime - getTimeStamp()
	Dprint('ExtensionSpeedUpView:onAutoSelect', self.v_finishTime, _curTime, self.v_itemMinTime)
	self.m_slider:setValue(0)
	if self.v_itemShowData and #self.v_itemShowData > 0 then
		self.ui.m_btnUse:setEnabled(true)
		self.ui.m_btnGold:setEnabled(true)
		local _isFind = false
		for i, v in ipairs(self.v_itemShowData or {}) do
			local _info = ToolController:call("getToolInfoByIdForLua", v)
			if _info then
				local _itemCount = _info:call("getCNT")
				local _time = atoi(_info:getProperty("paras")[3])
				if _itemCount > 0 and _time > 0 and _curTime > _time then
					Dprint('ExtensionSpeedUpView:onAutoSelect', _time, self.v_itemMinTime, _curTime, math.ceil(_curTime / _time), math.floor(_curTime / _time))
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
function ExtensionSpeedUpView:onSelect(itemId, itemUseCount)
	Dprint('ExtensionSpeedUpView:onSelect', itemId, itemUseCount)
	CCSafeNotificationCenter:postNotification("ExtensionSpeedUpCell:onSelect", CCInteger:create(itemId))
	self.v_itemId = 0
	local _info = ToolController:call("getToolInfoByIdForLua", itemId)
	if _info then
		local _itemCount = _info:call("getCNT")
		if _itemCount > 0 then
			self.v_itemId = itemId
			if itemUseCount == nil then
				local _curTime = self.v_finishTime - getTimeStamp()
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
function ExtensionSpeedUpView:onClickBtnSub()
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
function ExtensionSpeedUpView:onClickBtnAdd()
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
function ExtensionSpeedUpView:onClickBtnUse()
	local _curTime = self.v_finishTime - getTimeStamp()
	local _freeTime = 0
	local _itemUseCount = tonumber(self.m_inputBox:getText()) or 0
	if _itemUseCount == 0 or self.v_itemId == 0 then
		Dprint('ExtensionSpeedUpView:onClickBtnUse [error]', _itemUseCount, self.v_itemId)
		return
	end

	local _info = ToolController:call("getToolInfoByIdForLua", self.v_itemId)
	if _info then
		local _itemTime = tonumber(_info:getProperty("paras")[3]) or 0
		local _addTime = _itemTime * _itemUseCount

		local function confirmFunc()
			Dprint('ExtensionSpeedUpView:onClickBtnUse-confirmFunc')
			self.ui.m_btnUse:setEnabled(false)
			self.ui.m_btnGold:setEnabled(false)			
			local goodsStr = tostring(self.v_itemId)..";"..tostring(_itemUseCount)
			DataController.ExtensionDataController:goodsSpeedUpExtension(self.buildUid,self.v_type,goodsStr)
			local _itemCount = _info:call("getCNT")
			_info:call("setCNT", _itemCount - _itemUseCount)							
		end
		local _limitTime = ToolController:call("getInstance"):getProperty("maxLimitTime")
		Dprint('ExtensionSpeedUpView:onClickBtnUse _limitTime', _limitTime)
		if _addTime + _freeTime - _curTime > _limitTime then
			-- 101036=领主大人，您选择加速的时间远远大于计时器中的剩余时间，确认是否使用？
			YesNoDialog:show(getLang("101036"), confirmFunc)
		else
			confirmFunc()
		end
	end
end

-- 点击金币加速
function ExtensionSpeedUpView:onClickBtnGold()
	local function confirmFunc()	
		if self.v_finishTime > getTimeStamp() then
			local gold = CCCommonUtilsForLua:call("getGoldByTime", tmpTime)
			if self.v_goldCount <= GlobalData:call("getPlayerInfo"):getProperty("gold") then
				DataController.ExtensionDataController:goldSpeedUpExtension(self.buildUid,self.v_type)
				PopupViewController:call("goBackPopupView")
			else
				YesNoDialog:call("gotoPayTips")
			end
		else			
			PopupViewController:call("goBackPopupView")
		end
	end

	-- 102283=领主大人，只需花费少量金币即可完成当前队列！
	-- 104903=加速
	YesNoDialog:call("showTime", getLang("102283"), cc.CallFunc:create(confirmFunc), self.v_curTime, getLang("104903"))
end

-- 立即完成
function ExtensionSpeedUpView:onClickBtnQuickFinish()
	local _multyType = 11
	local info = DataController.ExtensionDataController:getExtensionInfoByIdType(self.v_buildingKey,self.v_type)
	self.v_startTime = tonumber(info:getProperty("startTime"))/1000 or 0
	self.v_finishTime = tonumber(info:getProperty("completeTime"))/1000 or 0
	self.v_curTime = self.v_finishTime - self.v_startTime
    if canMultyGoodsContainTime(_multyType, self.v_curTime) then
		local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(_multyType, self.v_curTime)
		PopupViewController:addPopupView(view)
	else
		local itemId = "QueueSpeedUP_13" --城建加速道具获取
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		local view = ItemGetMethodView:create(itemId)
		PopupViewController:call("addPopupView", view)
	end
end

function ExtensionSpeedUpView:useMultySpeedFunBack(Ref)
	local tbl = dictToLuaTable(Ref)
	if nil ~= tbl and tbl.multySpeedType then
		local multySpeedType = tbl.multySpeedType
		if tonumber(multySpeedType) == 1 then
            local tempGoodsStr = ""
            if tbl.tempGoodsStr then
                tempGoodsStr = tbl.tempGoodsStr
			end
			dump(tempGoodsStr,"hxq useMultySpeedFunBack tempGoodsStr is ")
			DataController.ExtensionDataController:goodsSpeedUpExtension(self.buildUid,self.v_type,tempGoodsStr)
        end
    end    

end

return ExtensionSpeedUpView