local BankSaveDrawView = class("BankSaveDrawView", 
	function() 
		return PopupBaseView:create() 
	end
)
function BankSaveDrawView:create(data,index,type,bank_type)
	-- MyPrint("-------call BankSaveDrawView:create -----",index,"type =",type)
	local view = BankSaveDrawView.new()
	require("game.Bank_new.BankSaveDrawView_ui"):create(view,1)
	if type == nil and view:initView(data,index,type,bank_type) == false then 
		view = nil    
    elseif type == 2 and  view:initView2(data,index,type,bank_type) == false then
        view = nil 
	end
	return view
end

function BankSaveDrawView:initView(data,index,type,bank_type)
    self:setIsHDPanel(true)
    -- dump(data,"BankSaveDrawView:initView")
	self.m_data   = data
	self.m_index  = index
	self.m_max    = data.max
	self.m_min    = data.min
	self.m_hireNum= data.min
    self.m_endTime = data.time
    self.m_banktype = bank_type

	self.ui.m_titleLabel:setString(_lang("180118"))
	local str_rata = string.format("%s%%",tostring(self.m_data.rate))
	self.ui.m_earningsLabel:setString(_lang("149308"))
    self.ui.m_rateNum1Label:setString(str_rata)

    local extra_rata = string.format("%s%%",tostring(data.extraRate))
    self.ui.m_extra1Label:setString(_lang("149307"))
    self.ui.m_rateNum2Label:setString(extra_rata) --额外利率
    self.total_rate = tonumber(data.extraRate) + tonumber(data.rate)
    self.m_time = data.time--投资时间
    local str_time = format_time(self.m_time)
    self.ui.m_deadlineLabel:setString(_lang("149309"))
    self.ui.m_deadNumLabel:setString(str_time)
    --限制
    self.ui.m_leastLabel:setString(_lang("149310"))
    self.ui.m_leastNumLabel:setString(CC_CMDITOA(data.min))

    self.ui.m_okButton:setTitleForState(_lang("149313"), cc.CONTROL_STATE_NORMAL)
    self.ui.m_desLabel:setString(_lang("149312"))

    local m_sliderBg = CCLoadSprite:call("createScale9Sprite","huadongtiao3.png");
    m_sliderBg:setInsetBottom(5)
    m_sliderBg:setInsetLeft(5)
    m_sliderBg:setInsetRight(5)
    m_sliderBg:setInsetTop(5)
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(304/2, 25))
    m_sliderBg:setContentSize(cc.size(280,18))
	local bgSp = CCLoadSprite:call("createSprite","huadongtiao3.png")
    local proSp = CCLoadSprite:call("createSprite","UI_jindutiao.png")
    local thuSp = CCLoadSprite:call("createSprite","huadongtiao1.png")
    bgSp:setScaleY(0.8)
	self.m_goldSlider = CCSliderBar:call("createSlider",m_sliderBg, proSp, thuSp)
    self.m_goldSlider:setMinimumValue(self.m_min/self.m_max)
    self.m_goldSlider:setMaximumValue(1.0)
    self.m_goldSlider:call("setProgressScaleX",280/proSp:getContentSize().width)
    self.m_goldSlider:setTag(1)
    self.m_goldSlider:call("setLimitMoveValueEx",25)
    -- self.m_trainSlider:setTouchPriority(Touch_Popup);
    
    local function valueChanged(pSender)
        self:sliderCallBack(pSender)
    end
    self.m_goldSlider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
    self.ui.m_sliderContainer:addChild(self.m_goldSlider, 1);

    -- 输入框
    local editSize = self.ui.m_pEditNode:getContentSize()
    local editpic = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
    editpic:setContentSize(editSize)
    editpic:setInsetBottom(1)
    editpic:setInsetTop(1)
    editpic:setInsetRight(1)
    editpic:setInsetLeft(1)
    self.m_editBox = CCEditBox:create(editSize, editpic)
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_editBox:setText(self.m_hireNum)
    self.m_editBox:setMaxLength(12)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setPosition(ccp(editSize.width / 2, editSize.height / 2))
    self.ui.m_pEditNode:addChild(self.m_editBox)

    -- 输入框回调
    local function editCB(strEventName, pSender)
        if tostring(pSender) == "began" then
            -- 光标进入，选中全部内容
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn()
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) -- 输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    self.ui.m_sp_p_2:setVisible(false)
    self.ui.m_spr_dp_2:setVisible(false)
    self.ui.m_line_2:setVisible(false)

    local icon = CCCommonUtilsForLua:getPropById(self.m_data.type,"icon")
    if icon == nil or icon == "" then
		icon = "ui_gold.png"
	end
    self.ui.m_icon_1:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
    self.ui.m_icon_2:setSpriteFrame(CCLoadSprite:call("loadResource", icon))

    local size = self.ui.m_icon_1:getContentSize()
    self.ui.m_icon_1:setScale(35/size.width)
    self.ui.m_icon_2:setScale(35/size.width)

    if self.m_banktype == BankViewType.BANK_FINANCE then
        self.ui.m_extra1Label:setVisible(false)
        self.ui.m_rateNum2Label:setVisible(false)
        self.ui.m_leastLabel:setString(_lang("660934")) -- 660934=起购要求
        self.ui.m_desLabel:setString(_lang("660936")) -- 660936=购买后无法取消，只能在取款期限结束后领取
        -- self.ui.m_incomeTextLabel:setVisible(true)
        -- self.ui.m_incomeNumLabel:setVisible(true)
        self.ui.m_incomeTextLabel:setString(_lang("660933")) -- 660933=预期收益
        local total = self:calIncome()
        self.ui.m_incomeNumLabel:setString(CC_CMDITOA(total))
        self.ui.m_deadlineLabel:setString(_lang("660930")) -- 660930=购买截止
        local act = ActivityController:call("getActObj", self.m_data.activityId)
        if act then
            local startTime = tonumber(act:getProperty("startTime"))
            local endTime = tonumber(act:getProperty("endTime"))
            local now = getWorldTime()
            if startTime <= now and now < endTime then
                self.ui.m_deadNumLabel:setString(format_time(endTime-now)) -- 理财产品的活动时间倒计时
                self.ui.m_okButton:setEnabled(true)
            else
                self.ui.m_deadNumLabel:setString(_lang("660931")) -- 660931=已结束
                self.ui.m_okButton:setTitleForState(_lang("660931"), cc.CONTROL_STATE_NORMAL)
                self.ui.m_okButton:setEnabled(false)
            end
        else
            self.ui.m_deadNumLabel:setString(_lang("660931")) -- 660931=已结束
            self.ui.m_okButton:setTitleForState(_lang("660931"), cc.CONTROL_STATE_NORMAL)
            self.ui.m_okButton:setEnabled(false)
        end
    else
        -- self.ui.m_incomeTextLabel:setVisible(false)
        -- self.ui.m_incomeNumLabel:setVisible(false)
    end

    -- MyPrint("BankSaveDrawView:initView over")
	return true
end	

function BankSaveDrawView:initView2(data,index,type,bank_type)
    self:setIsHDPanel(true)
    -- dump(data,"BankSaveDrawView data")
    self.m_type = type
    self.m_data = data
    self.m_endTime = data.endTime/1000
    self.m_banktype = bank_type

    local str_rata = string.format("%s%%",tostring(self.m_data.rate))
    local extra_rata = string.format("%s%%",tostring(data.extraRate))
    self.ui.m_earningsLabel:setString(_lang("149325"))
    self.ui.m_extra1Label:setString(_lang("149308"))
    self.ui.m_rateNum2Label:setString(str_rata)
    self.ui.m_extra2Label:setString(_lang("149307"))
    self.ui.m_timeLabel:setString(_lang("149323"))
    self.ui.m_yetLabel:setString(_lang("149324"))
    self.ui.m_desLabel:setString(_lang("149312"))
    self.ui.m_okButton:setTitleForState(_lang("149314"), cc.CONTROL_STATE_NORMAL)
    self.ui.m_line_2:setVisible(false)
    self.ui.m_extraNum3Label:setString(extra_rata)
    self.ui.m_yetIcon:setVisible(true)
    self.ui.m_icon_1:setVisible(false)
    self.ui.m_editBoxNode:setVisible(false)
    self.ui.m_yetNumLabel:setString(CC_CMDITOA(data.num))
    self.total_rate = tonumber(data.extraRate) + tonumber(data.rate)
    local total  = math.ceil((self.total_rate/100 + 1) * self.m_data.num) -- 改为向上取整
    self.ui.m_rateNum1Label:setString(CC_CMDITOA(total))
    local now_time = getTimeStamp() 
    -- local curTime = getTimeStamp() 
    self.d_time  = (self.m_endTime - now_time )
    if self.d_time < 0 then 
        self.d_time = 0 
    end
    local str_left_time = format_time(self.d_time)
    local str_begin_time = format_time(tonumber(data.time) - tonumber(self.d_time))

    self.ui.m_timeNumLabel:setString(str_left_time)
    -- MyPrint("BankSaveDrawView now_time ",now_time,"end time ",self.m_endTime ,"and d_time ",self.d_time)
    if self.m_endTime < now_time then 
        self.ui.m_okButton:setTitleForState(_lang("168533"), cc.CONTROL_STATE_NORMAL)
    end

    local function updatefunc(dt)
        self:update(dt)
    end 
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1, false)
    self.ui.m_sp_p_2:setVisible(false)
    self.ui.m_spr_dp_2:setVisible(false)

    local icon = CCCommonUtilsForLua:getPropById(self.m_data.type,"icon")
    if icon == nil or icon == "" then
		icon = "ui_gold.png"
	end
    self.ui.m_yetIcon:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
    local size = self.ui.m_yetIcon:getContentSize()
    self.ui.m_yetIcon:setScale(35/size.width)
    
    if self.m_banktype == BankViewType.BANK_FINANCE then
        -- self.ui.m_incomeTextLabel:setVisible(false)
        -- self.ui.m_incomeNumLabel:setVisible(false)
        self.ui.m_yetLabel:setString(_lang("660932")) -- 660932=已购买数额
        self.ui.m_desLabel:setString(_lang("660936")) -- 660936=购买后无法取消，只能在取款期限结束后领取
        self.ui.m_okButton:setTitleForState(_lang("660935"), cc.CONTROL_STATE_NORMAL)
        self.ui.m_okButton:setEnabled(self.m_endTime < now_time)
        self.ui.m_extra2Label:setVisible(false)
        self.ui.m_extraNum3Label:setVisible(false)
    else
        self.ui.m_okButton:setEnabled(true)
        if self.m_endTime < now_time then 
            self.ui.m_okButton:setTitleForState(_lang("168533"), cc.CONTROL_STATE_NORMAL)
            self.ui.m_okButton:setEnabled(true)
        end
    end

    if self.m_endTime < now_time then 
        self.ui.m_okButton:setTitleForState(_lang("168533"), cc.CONTROL_STATE_NORMAL)
        self.ui.m_okButton:setEnabled(true)
    end

    return true
end

function BankSaveDrawView:calIncome() -- 向上取整返回
    local now_time =  getTimeStamp()
    local finish_time  = (self.m_endTime  + now_time )
    local str_left_time = CCCommonUtilsForLua:call("timeStampToDHM",finish_time)
    local total  =  (self.total_rate/100 + 1) * self.m_hireNum
    return math.ceil(total)
end

function BankSaveDrawView:update(t)
    self.d_time  = self.d_time - t
    if self.d_time < 0 then 
        self.d_time = 0
        if self.m_entryId then
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
            self.m_entryId = nil
        end
        self.ui.m_okButton:setTitleForState(_lang("168533"), cc.CONTROL_STATE_NORMAL)
    end
    local str_left_time = format_time(self.d_time)
    self.ui.m_timeNumLabel:setString(str_left_time)
end

function BankSaveDrawView:onExit( )
    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function BankSaveDrawView:editBoxReturn()
    local numStr = self.m_editBox:getText()
    local num = tonumber(numStr) or self.m_hireNum
    local min = tonumber(self.m_min)
    local max = tonumber(self.m_max)
    if num < min then
        num = min
    elseif num > max then
        num = max
    end
    self.m_hireNum = num

    -- 更新界面
    self.m_editBox:setText(self.m_hireNum)

    if self.m_banktype == BankViewType.BANK_FINANCE then
        local total = self:calIncome()
        self.ui.m_incomeNumLabel:setString(CC_CMDITOA(total))
    end

    if max <= 0 then
        self.m_goldSlider:setTouchEnabled(false)
        self.m_goldSlider:setValue(0.0)
    else
        self.m_goldSlider:setTouchEnabled(true)
        self.m_goldSlider:setValue(1.0 * num / max)
    end
end


function BankSaveDrawView:sliderCallBack( pSender )
	self.m_hireNum = math.floor(self.m_goldSlider:getValue() * self.m_max + 0.5);
    if tonumber(self.m_hireNum)  < tonumber(self.m_min) then 
        self.m_hireNum  = self.m_min
    end
    self:refreshNum();
    -- MyPrint("BankSaveDrawView:sliderCallBack",self.m_hireNum)
    if self.m_banktype == BankViewType.BANK_FINANCE then
        local total = self:calIncome()
        self.ui.m_incomeNumLabel:setString(CC_CMDITOA(total))
    end
end

function BankSaveDrawView:refreshNum()
    self.m_editBox:setText(self.m_hireNum)
end

function BankSaveDrawView:onOkButtonClick(pSender, event)
    -- if ElexSdkUtil:call("getIsWatched") then
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("149454"))
    --     return
    -- end

    if self.m_type == nil then 
	   self:showYesNo()
    elseif self.m_type == 2 then --领取奖励
        -- MyPrint("BankSaveDrawView  onOkButtonClick")

        if self.d_time > 0 then
            local view = require("game.Bank_new.BankStopView"):create(self.m_data)
            PopupViewController:call("addPopupView", view)
            PopupViewController:call("removePopupView",self)
        else
            local cmd = BankDrawMoneyCmd:create(self.m_data.key)
            cmd:send()
            CCSafeNotificationCenter:postNotification("MSG_RELOAD_BANK_BAG",CCString:create(self.m_data.key))
            PopupViewController:call("removePopupView",self)
        end
    end
end

function BankSaveDrawView:checkCountByBankType()
    local need_count = tonumber(self.m_hireNum)
    if self.m_banktype == BankViewType.BANK_FINANCE then
        if self.m_data.currType == BankProductType.DIAMOND then -- 钻石理财
            local diamond_cnt = PlayerInfoController:getCrystalGold()
            if diamond_cnt < need_count then
                CCCommonUtilsForLua:call("flyText", _lang("102198")) -- 102198=道具不足
                return false
            end
        elseif self.m_data.currType == BankProductType.GOODS then -- 道具理财
            local toolInfo = ToolController:call("getToolInfoForLua",tonumber(self.m_data.currId))
            local tool_cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
            if tool_cnt < need_count then
                CCCommonUtilsForLua:call("flyText", _lang("102198")) -- 102198=道具不足
                return false
            end
        end
    else -- 金币投资
        local gold_cnt = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
        if gold_cnt < need_count then
            CCCommonUtilsForLua:call("flyText", _lang("102198")) -- 102198=道具不足
            return false
        end
    end
    return true
end

function BankSaveDrawView:showYesNo( )
    -- 增加检测金币/钻石/道具数量
    if not self:checkCountByBankType() then
        return
    end
    -- 判断理财总数目是否达到上限
    local bank_finance_open = CCCommonUtilsForLua:isFunOpenByKey("bank_finance_open")
    local curDepositNum = 0
    if BankController:getInstance().m_deposit_list ~= nil then
        curDepositNum = curDepositNum + #(BankController:getInstance().m_deposit_list or {})
    end
    if bank_finance_open and BankController:getInstance().m_finance_deposit_list ~= nil then
        curDepositNum = curDepositNum + #(BankController:getInstance().m_finance_deposit_list or {})
    end

    local maxDepositNum = 0
    local imperialInfo = GlobalData:call("shared"):getProperty("imperialInfo")
    for k, v in pairs (imperialInfo) do
        if math.floor(k / 1000) == FUN_BUILD_BANK then
            maxDepositNum = maxDepositNum + v:getProperty("para3")
        end
    end
    if curDepositNum >= maxDepositNum then
        CCCommonUtilsForLua:call("flyText", _lang_1("149479", CC_ITOA(maxDepositNum))) -- -- 149479=当前购买的理财产品已达上限数量{0}个，无法继续购买。
        return
    end

    -- 判断某类理财数目是否达到上限
    if self.m_banktype == BankViewType.BANK_FINANCE then
        local max_count = BankController:getInstance():getFinanceMaxCount(self.m_data.currType, self.m_data.currId)
        if self.m_data.currType == BankProductType.DIAMOND then -- 钻石理财
            if not BankController:getInstance():checkCanInvestDiamond() then
                CCCommonUtilsForLua:call("flyText", _lang_1("660939", CC_ITOA(max_count))) -- -- 660939=当前购买的钻石理财产品已达上限数量{0}个，无法继续购买。
                return
            end
        elseif self.m_data.currType == BankProductType.GOODS then -- 道具理财
            if not BankController:getInstance():checkCanInvestGoods(self.m_data.currId) then
                local name = _lang(CCCommonUtilsForLua:getPropById(self.m_data.type,"name"))
                CCCommonUtilsForLua:call("flyText", _lang_2("660940", CC_ITOA(max_count),name)) -- -- 660940=当前购买的{0}理财产品已达上限数量{1}个，无法继续购买。
                return
            end
        elseif  self.m_data.currType == BankProductType.GOLD then -- 金币理财
            if not BankController:getInstance():checkCanInvestGold() then
                -- local name = _lang(CCCommonUtilsForLua:getPropById(self.m_data.type,"name"))
                CCCommonUtilsForLua:call("flyText", _lang_2("660946", CC_ITOA(max_count))) -- -- 660946=当前购买的金币理财已达上限数量{0}个，无法继续购买。
                return
            end
        else
            return
        end
    else -- 金币投资
        if not BankController:getInstance():checkCanInvestGold() then
            local max_count = BankController:getInstance().m_curr_type_max[BankProductType.GOLD]
            CCCommonUtilsForLua:call("flyText", _lang_1("149479", CC_ITOA(max_count))) -- -- 149479=当前购买的理财产品已达上限数量{0}个，无法继续购买。
            return
        end
    end

    local function confirmFunc()
        local  cmd = BankProductsBuyCmd:create(self.m_data.type ,self.m_hireNum)
        cmd:send()
        local key = self.m_data.key
        -- MyPrint("postNotification the key ",key)
        -- CCSafeNotificationCenter:postNotification("MSG_RELOAD_BANK_BAG",CCString:create(key))
        PopupViewController:call("removePopupView",self)
    end

    local now_time =  getTimeStamp()
    local finish_time  = (self.m_endTime  + now_time )
    -- local str_left_time = format_time(d_time)
    local str_left_time = CCCommonUtilsForLua:call("timeStampToDHM",finish_time)

    local total  =  math.ceil((self.total_rate/100 + 1) * self.m_hireNum)
    -- MyPrint("showYesNo str_left_time",str_left_time,"total ",total,"self.m_hireNum",self.m_hireNum,"time ",self.m_endTime,"now_time",now_time)
    local name = _lang(CCCommonUtilsForLua:getPropById(self.m_data.type,"name"))
    local text = ""
    if self.m_data.currType == BankProductType.DIAMOND then
        text = _lang_4("660937",CC_CMDITOA(self.m_hireNum),name,str_left_time,CC_CMDITOA(total)) -- 660937=您将要投资{0}钻石购买{1}\n预计到期时间{2}\n预计可收益钻石{3}(含本金)\n是否确认购买？
    elseif self.m_data.currType == BankProductType.GOODS then
        local goods_name = getLang(CCCommonUtilsForLua:getPropByIdGroup("goods",self.m_data.currId,"name"))
        text = getLang("660938",CC_CMDITOA(self.m_hireNum),goods_name,name,str_left_time,CC_CMDITOA(total)) -- 660938=您将要投资{0}{1}购买{2}\n预计到期时间{3}\n预计可收益{4}{5}(含本金)\n是否确认购买？
    elseif self.m_data.currType == BankProductType.GOLD then
        if BankController:getInstance():isFinanceGold(self.m_data.type) then
            text = _lang_4("660945",CC_CMDITOA(self.m_hireNum),name,str_left_time,CC_CMDITOA(total)) -- 660945=您将要投资{0}金币购买{1}，预计收益金币{2}(含本金)\n到期时间{3}，到期前不可取出，是否确认购买？
        else
            text = _lang_4("149327",CC_CMDITOA(self.m_hireNum),name,str_left_time,CC_CMDITOA(total))
        end
    end
    YesNoDialog:show(text, confirmFunc)
end

function BankSaveDrawView:onClickCloseBtn()
	 PopupViewController:call("removePopupView",self)
end

return BankSaveDrawView
