--纷争科技 捐献

local  FactionKingdomTechDonateView = class("FactionKingdomTechDonateView", function()
    return PopupBaseView:create()
end)


function FactionKingdomTechDonateView:create(params)
    -- dump(params)
    local view = FactionKingdomTechDonateView.new()
    Drequire("game.NewWorld.tech.FactionKingdomTechDonateView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    end
    return false
end

function FactionKingdomTechDonateView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    self.ctl = require("game.NewWorld.tech.FactionKingdomTechController").getInstance()
    self.data = params
    return true
end


function FactionKingdomTechDonateView:onEnter()
    self.ui.m_title:setString( getLang("52248157") )

    utils.resetItemIcon(self.ui.m_pSpriteItemPrice,self.ctl:getItemCostsId())
    utils.resetItemIcon(self.ui.m_pSpriteItemPrice2,self.ctl:getItemCostsId())
    -- CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.ctl:getItemCostsId()), self.ui.m_iconNode, CCSizeMake(65, 65))
    -- CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.ctl:getItemCostsId()), self.ui.m_iconNode2, CCSizeMake(65, 65))

    self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", self.data.icon..".png"))
    self:updateView()

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(true)
end

function FactionKingdomTechDonateView:createScroll()
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_scrollParent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,1))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_scrollParent:addChild(scrollView)
    self.m_scrollView = scrollView;
    local label = cc.Label:createWithSystemFont(name, "Helvetica", 18, cc.size(360,0))   
    label:setColor(self.ui.m_des:getColor())  
    label:setAnchorPoint(cc.p(0,1)) 
    scrollView:addChild(label)  
    self.m_scrollLabel = label        
end

function FactionKingdomTechDonateView:updateView()
    self.ui.m_lv:setString( self.data.scienceLv .."/".. self.ctl:getMaxLevelById(self.data.scienceId) )
    self.ui.m_name:setString( getLang(self.data.name ) )
    self.ui.m_des:setString( getLang(self.data.description) )
    self.ui.m_des:setVisible(true)
    if self.ui.m_des:getContentSize().height > self.ui.m_scrollParent:getContentSize().height then
        if self.m_scrollView == nil then
            self:createScroll()
        end
        self.ui.m_des:setVisible(false)
        self.m_scrollLabel:setString( getLang(self.data.description) )
        self.m_scrollView:setContentSize(CCSize(self.ui.m_scrollParent:getContentSize().width, self.m_scrollLabel:getContentSize().height))
        self.m_scrollView:setContentOffset(CCPoint(0,  self.ui.m_scrollParent:getContentSize().height - self.m_scrollLabel:getContentSize().height))
    end

    -- dump(self.data)
    
    --此处处理最大等级的情况
    if self.data.isMaxLv then 
        self.ui.m_donateBtn:setEnabled( false )
        self.ui.m_tag1:setVisible(false)
        self.ui.m_tag2:setVisible(false)
        self.ui.m_tag3:setVisible(false)

        self.ui.m_exp:setString("MAX")
        self.ui.m_process:setScaleX( 1 )

        self.ui.m_nextLv:setVisible( not self.data.isMaxLv )
        self.ui.m_nextEf:setVisible( not self.data.isMaxLv )
        self.ui.m_nextSc:setVisible( not self.data.isMaxLv )
    else
        self.ui.m_donateBtn:setEnabled( self.ctl:getItemNumById(self.ctl:getItemCostsId()) ~= 0 )
        self.ui.m_tag1:setVisible(true)
        self.ui.m_tag2:setVisible(true)
        self.ui.m_tag3:setVisible(true)

        local nextCostNum = string.split(self.data.nextCosts, ";")
        self.ui.m_exp:setString( self.data.scienceExp .."/".. nextCostNum[2] )
        
        self.ui.m_process:setScaleX( tonumber(self.data.scienceExp) / tonumber(nextCostNum[2]) )
        self.ui.m_nextLv:setString( self.data.nextConfig.scienceLv )

        if self.data.nextConfig.effectIds == nil or self.data.nextConfig.effectValues == nil then 
            self.ui.m_tag2:setVisible(false)
            self.ui.m_nextEf:setString( "" )
        else
            local effectIds = string.split(self.data.nextConfig.effectIds, ";")
            local effectValues = string.split(self.data.nextConfig.effectValues, ";")
    
            local subStr = tonumber(effectValues[1])
            local strFormat = subStr == math.floor(subStr) and '%0d' or nil
            self.ui.m_nextEf:setString( DataController.LuaEffectController:getEffectFormatStr(effectIds[1], effectValues[1], strFormat) )
        end
        
        self.ui.m_nextSc:setString( self.data.nextConfig.kingdomScore )
    end

    self.ui.m_costNum:setString( getLang("52248164", self.ctl:getItemNumById(self.ctl:getItemCostsId())) )
    

    self.ui.m_lvLabel:setString(getLang("52248158"))
    self.ui.m_efLabel:setString(getLang("52248159"))
    self.ui.m_scLabel:setString(getLang("52248160"))

    self.ui.m_curLv:setString( self.data.scienceLv )

    if self.data.effectIds == nil or self.data.effectValues == nil then 
        self.ui.m_efLabel:setString("")
        self.ui.m_curEf:setString( "" )
    else
        local effectIds = string.split(self.data.effectIds, ";")
        local effectValues = string.split(self.data.effectValues, ";")
    
        local subStr = tonumber(effectValues[1])
        local strFormat = subStr == math.floor(subStr) and '%0d' or nil
        self.ui.m_curEf:setString( DataController.LuaEffectController:getEffectFormatStr(effectIds[1], effectValues[1], strFormat) )
    end
    
    self.ui.m_curSc:setString( self.data.kingdomScore )

    self.donateNum = tonumber( self.ctl:getItemNumById(self.ctl:getItemCostsId()) )
    self.maxDonateNum = self.donateNum
    --m_donateBtn
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_donateBtn, getLang("52248157"))

    --文本框
    if self.m_editBox == nil then 
        local img = CCLoadSprite:call("createScale9Sprite", "bg_di_1.png")  
        img:setAnchorPoint(0.5, 0.5)
        self.m_editBox = cc.EditBox:create(self.ui.m_edNode:getContentSize(), img)  --输入框尺寸，背景图片
        self.m_editBox:setPosition(self.ui.m_edNode:getContentSize().width / 2,self.ui.m_edNode:getContentSize().height / 2)
        self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
        self.m_editBox:setFontSize(22)
        self.m_editBox:setFontColor(cc.c3b(249, 227, 149))
        self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
        self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
        self.m_editLastTime = "0"--控制数字输出
        local function editCB (strEventName,pSender)
            if tostring(pSender) == "return" then
                self:editBoxEvent()
            end
        end
        self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
        self.ui.m_edNode:addChild(self.m_editBox)
    end
	

    --初始化m_slider
	local sliderW = 280
    if self.m_slider == nil then 
	    local thunmImg = CCLoadSprite:createSprite("icon_03_1.png")
        local progImg = CCLoadSprite:createSprite("bg_xuetiao_2.png") 
        local bgImg =  CCLoadSprite:createSprite("bg_xuetiao_di_1.png") 

        bgImg:setContentSize(CCSize(sliderW,18))
        bgImg:setVisible(false)


        local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "bg_xuetiao_di_1.png")
        m_sliderBg:setInsetBottom(5)
        m_sliderBg:setInsetLeft(5)
        m_sliderBg:setInsetRight(5)
        m_sliderBg:setInsetTop(5)
        -- m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
        m_sliderBg:setPosition(ccp(-1,-2))
        m_sliderBg:setContentSize(CCSize(sliderW,19))
        self.ui.m_sl:addChild( m_sliderBg )

        self.m_slider = cc.ControlSlider:create(bgImg,progImg,thunmImg)
        self.m_slider:setAnchorPoint(CCPoint(0.5,0.5))
	    self.m_slider:setPosition(ccp(0, -2))
	    self.m_slider:setEnabled( true )
	    self.m_slider:setMinimumValue( 0.0 )
	    -- self.m_slider:setMaximumValue( self.maxDonateNum )
        
    
        -- local proSp = CCLoadSprite:call("createSprite","bg_xuetiao_1.png")
        -- local thuSp = CCLoadSprite:call("createSprite","icon_03_1.png")
    
        -- self.m_slider = CCSliderBar:call("createSlider",m_sliderBg, proSp, thuSp)
    
        -- self.m_slider:setMinimumValue(0.0)
        -- self.m_slider:call("setProgressScaleX", sliderW/proSp:getContentSize().width)
        -- self.m_slider:setTag(1)
        -- self.m_slider:call("setLimitMoveValueEx", 20)
        -- self.m_slider:setEnabled(true)
        local function valueChanged(pSender)
            self:moveSlider()
        end
        self.m_slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
    
        self.ui.m_sl:addChild( self.m_slider )
    end
    self.m_slider:setMaximumValue( self.maxDonateNum )
	
    self.m_slider:setValue( 0 )
    self.m_invalideSlider = false
end


function FactionKingdomTechDonateView:onDonateClick()
    self.ctl:reqDonate( self.data.scienceId, self.donateNum)
    -- PopupViewController:call("goBackPopupView")
    registerScriptObserver(self, self.updateProcess, "FactionKingdomTech_Get_Data")
end

function FactionKingdomTechDonateView:updateProcess()
    local newdata = self.ctl:getTechDataForView()
    for _, v in pairs(newdata) do
        if v.scienceId == self.data.scienceId then 
            self.data = v
            -- local nextCostNum = string.split(self.data.nextCosts, ";")
            -- dump(self.data)
            -- self.ui.m_process:setScaleX(tonumber(tonumber(self.data.scienceExp) / tonumber(nextCostNum[2])) )
            -- self.ui.m_exp:setString( self.data.scienceExp .."/".. nextCostNum[2] )
            self:updateView()
            if self.data.isMaxLv then 
                LuaController:flyHint("", "", getLang("52248163"))--52248163=当前科技已经达到最大等级
            end
        end
    end
end

function FactionKingdomTechDonateView:onExit()
    unregisterScriptObserver(self, "FactionKingdomTech_Get_Data")
end

function FactionKingdomTechDonateView:moveSlider()
    -- dump("ddd")
	if self.m_invalideSlider then
		self.m_invalideSlider = false
		return
	end
	local percent = self.m_slider:getValue()
    -- dump(percent)
	local trainMax = self.maxDonateNum
    -- dump(percent)
	-- -- 改成 四舍五入，以减少 百分比 和 绝对值 转换过程中的精度损失
	local num = math.floor(percent * trainMax + 0.5)
	if (num <= 0 and trainMax <= 0) then
		num =  1
		self.m_invalideSlider = true
		self.m_slider:setValue(1)
	elseif (num < 1 and trainMax > 0) then
		self.m_invalideSlider = true
		local value = 1.0 / trainMax
		self.m_slider:setValue(value)
		num = 1
	end
	self:refreshTrainNumText(num) 
end

--输入框
function FactionKingdomTechDonateView:editBoxEvent()
	local numStr = self.m_editBox:getText()
	local num = 1
	if (numStr ~= "") then
		num = string.gsub(numStr, ",", "")
		num = atoi(num)
	end	
    -- dump(numStr)
	local trainMax = self.maxDonateNum
	num = math.max(1, num)
	num = math.min(num, trainMax)
	self.m_slider:setValue(num)
end

function FactionKingdomTechDonateView:refreshTrainNumText()
    self.donateNum = math.ceil(self.m_slider:getValue())
    self.m_editBox:setText( self.donateNum )
end

function FactionKingdomTechDonateView:onAddClick()
    if self.donateNum < self.maxDonateNum then 
        self.m_slider:setValue( self.donateNum + 1)
    end
end

function FactionKingdomTechDonateView:onReduceClick()
    if self.donateNum > 0 then 
        self.m_slider:setValue( self.donateNum - 1)
    end
end

function FactionKingdomTechDonateView:onTouchBegan(x, y)
	self.onTouch = nil
    if isTouchInside(self.ui.m_touchLayer2,x,y) then
        return false
    end

    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = ccp(x,y)
        return true
    end
end

function FactionKingdomTechDonateView:onTouchEnded(x, y)
    if self.onTouch and ccpDistance(self.onTouch,ccp(x,y)) < 20 then
        -- PopupViewController:call("goBackPopupView")
        self:call("closeSelf")
    end
end

function FactionKingdomTechDonateView:closeView()
    self:call("closeSelf")
end

return  FactionKingdomTechDonateView