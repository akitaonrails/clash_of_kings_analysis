--[[
    EquipmentSmeltSelectMaterialView
    装备熔炼-选择材料
]]

local EquipmentSmeltSelectMaterialView = class("EquipmentSmeltSelectMaterialView", PopupBaseView)

local SmeltSelType = {
    SMELT_EQUIP    = 1,
    SMELT_MATERIAL = 2,
}
local sliderMin = 1

function EquipmentSmeltSelectMaterialView:create(matInfo)
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(matInfo.materialID))
    if nil == tinfo then
        return 
    end

    local view = EquipmentSmeltSelectMaterialView.new()
    Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltSelectMaterialView_ui"):create(view)
    if view:initView(matInfo, tinfo:call("getCNT")) then
        return view
    end

    return view
end

function EquipmentSmeltSelectMaterialView:initView(matInfo, maxNum)
    registerTouchHandler(self)
    
    self.m_matInfo = matInfo
    self.m_itemId = matInfo.materialID
    self.m_maxNum = maxNum
    self.m_curNum = 1
    sliderMin = 1

    if self.m_maxNum <= 0 then
        self.m_maxNum = 0
        self.m_curNum = 0
        sliderMin = 0
        self.m_useBtn:setEnabled(false)
        self.m_btnMax:setEnabled(false)
    end

    local goodUuid = ""
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemId))
    if toolInfo == nil then
        MyPrint("EquipmentSmeltSelectMaterialView getToolInfo fail with itemId "..tostring(self.m_itemId))
    else
        goodUuid = toolInfo:getProperty("uuid")
    end

    self.m_goodUuid = goodUuid

    self:initUI()
    -- self:refreshView()
    return true
end

function EquipmentSmeltSelectMaterialView:initEditBox()
    --文本框
    local img = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xinxi.png")  
    img:setAnchorPoint(0.5, 0.5)
    self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
    self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
    self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
    self.m_editBox:setFontSize(22)
    self.m_editBox:setFontColor(cc.c3b(255,255,255))
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.m_editBox:setPlaceHolder("1")

    if self.m_maxNum <= 0 then
        self.m_editBox:setPlaceHolder("0")
    end

    self.m_editLastTime = "0"--控制数字输出
    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            -- sender:selectedAll() --光标进入，选中全部内容
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用			
            if self.m_editBox:getText() ~= nil then
                local num = tonumber(self.m_editBox:getText())
                num = math.max(math.min(num, self.m_maxNum), sliderMin)
                self.m_curNum = num
                self.m_controlSlider:setValue(self.m_curNum)
                self:changeTitle(self.m_curNum)
            end
        elseif tostring(pSender) == "changed" then
            if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
                self.m_editBox:setText(self.m_editLastTime)
            end
            self.m_editLastTime = self.m_editBox:getText()
            -- 输入内容改变时调用		
            if tonumber(self.m_editBox:getText()) ~= nil then
                local num = tonumber(self.m_editBox:getText())
                num = math.max(math.min(num, self.m_maxNum), sliderMin)
                self.m_curNum = num
                self.m_controlSlider:setValue(self.m_curNum)
                self:changeTitle(self.m_curNum)
            end
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    self.ui.m_editNode:addChild(self.m_editBox)
end

function EquipmentSmeltSelectMaterialView:initUI()
    self:initEditBox()

    --滑动条
    local thunmImg = CCLoadSprite:createSprite("huadongtiao1.png")
	local progImg = CCLoadSprite:createSprite( "Common666_1tili.png")
    local progressSize = self.ui.m_progressBg:getContentSize()
	local progressWidth = progressSize.width
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "PRO_diban03.png")
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(progressWidth/2,26))
    m_sliderBg:setContentSize(CCSize(progressWidth,26))
	m_sliderBg:setVisible(false)
    self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
    self.m_controlSlider:call("setProgressScaleX", progressWidth/progImg:getContentSize().width)
    self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
    self.m_controlSlider:setEnabled( true )
    self.m_controlSlider:setMinimumValue( 1 )
    self.m_controlSlider:setMaximumValue( tonumber(self.m_maxNum) )

    --注册
    local function valueChanged(pSender)
        if nil == pSender then
            return
        end           
        local pControl = pSender
        -- print("XXXXXXX:"..pControl:getValue())
        local changedInt = math.ceil(pControl:getValue())
        if changedInt > self.m_maxNum then
            changedInt = self.m_maxNum
        end
        self.m_editBox:setText(tostring(changedInt));
        self.m_curNum = changedInt
        self:changeTitle(self.m_curNum)
    end
    self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
    self.ui.m_barNode:addChild(self.m_controlSlider)

    local _itemStr = tostring(self.m_itemId)
    self.ui.m_numMaxText:setString("/"..tostring(self.m_maxNum))
    self:changeTitle(atoi(self.m_editBox:getPlaceHolder()))

    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.m_matInfo.extraData.goods_id), self.ui.m_coinIcon, CCSizeMake(50, 50))
    -- self.ui.m_infoLabel:setString(getLang("10200315")) -- 10200315=熔炼后，选择的装备或者材料将会消失，确定熔炼么
end

function EquipmentSmeltSelectMaterialView:onEnter()

end

function EquipmentSmeltSelectMaterialView:onExit()
end

function EquipmentSmeltSelectMaterialView:onTouchBegan(x, y)
    return true
end

function EquipmentSmeltSelectMaterialView:onTouchMoved(x, y)
end

function EquipmentSmeltSelectMaterialView:onTouchEnded(x, y)
    if touchInside(self.ui.m_touchNode, x, y) == false then
        self.m_editBox:unregisterScriptEditBoxHandler()
        PopupViewController:call("removePopupView", self)
    end
end

function EquipmentSmeltSelectMaterialView:onClickBtnMax()

end

function EquipmentSmeltSelectMaterialView:onUseClick()
    -- 熔炼
    local num = atoi(self.m_editBox:getText())
    num = math.max(math.min(num, self.m_maxNum), sliderMin)

    if num <= self.m_maxNum then
        local paramTable = {
            {
                itemid = tostring(self.m_itemId),
                num = num,
            }
        }

        if #paramTable > 0 then
            -- 提示
            local confirm = function ()
                local paramArr = CCArray:create()
                for index, value in ipairs(paramTable) do
                    local dict = luaToDict4Cmd(value)
                    if dict then
                        paramArr:addObject(dict)
                    end
                end
                local cmd = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltCommand").create(SmeltSelType.SMELT_MATERIAL, paramArr)
                cmd:send()

                self.m_editBox:unregisterScriptEditBoxHandler()
                PopupViewController:call("removePopupView", self)
            end

            -- 10200315=熔炼后，选择的装备或者材料将会消失，确定熔炼么
            local msg = getLang("10200315")
            YesNoDialog:call("showYesNoFun", msg, cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("681272"))
        end    
    end
end

function EquipmentSmeltSelectMaterialView:onCloseButtonClick()
    self:call("closeSelf")
end

function EquipmentSmeltSelectMaterialView:onSubClick()
    local sliderValue = self.m_controlSlider:getValue() - 1
    sliderValue = math.max(sliderMin,sliderValue)
    self.m_curNum = sliderValue
    self.m_controlSlider:setValue(sliderValue)
    self:changeTitle(self.m_curNum)
end

function EquipmentSmeltSelectMaterialView:onAddClick()
    local sliderValue = self.m_controlSlider:getValue() + 1
    sliderValue = math.min(self.m_maxNum,sliderValue)
    self.m_curNum = sliderValue
    self.m_controlSlider:setValue(sliderValue)
    self:changeTitle(self.m_curNum)
end

function EquipmentSmeltSelectMaterialView:changeTitle(num)
    local totalCount = num * self.m_matInfo.rewardCount
    self.ui.m_numCost:setString(totalCount)
    -- 10200314=熔炼{0}X{1}，可获得{2}
    local rewardStr = string.join("", self.m_matInfo.rewardName, "X", tostring(totalCount))
    local msg = getLang("10200314", getLang("119026"), tostring(num), rewardStr)
    self.ui.m_infoLabel:setString(msg)
end

return EquipmentSmeltSelectMaterialView