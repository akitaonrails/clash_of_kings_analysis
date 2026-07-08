-- 巨龙s8竞猜控制类 DragonBattleS8QuizBetController

local DragonBattleS8QuizBetController = class("DragonBattleS8QuizBetController")
local _DragonBattleS8QuizBetController_ = _DragonBattleS8QuizBetController_ or nil

function DragonBattleS8QuizBetController.getInstance()
    if not _DragonBattleS8QuizBetController_ then
        _DragonBattleS8QuizBetController_ = DragonBattleS8QuizBetController.new()
    end
    return _DragonBattleS8QuizBetController_
end

function DragonBattleS8QuizBetController:ctor()
    self.quizTimeConfig = {}
    self.quizQuestionConfig = {}
    self.quizQ3Num = 0
    self:getQuizTimeConfig()
    self:getQuizQuestionConfig()
    self:getQuizQ3Num()
end

function DragonBattleS8QuizBetController:purge()
    self.quizTimeConfig = nil
    self.quizQuestionConfig = nil
end

function DragonBattleS8QuizBetController:initEditBox(editNode, inputType, sliderBar, btn)
    editNode:removeAllChildren()
	--输入框
	local editSize = editNode:getContentSize()
	local sprite9 = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
    local editBox = CCEditBox:create(editSize, sprite9)
    local inputLen = 20
    if inputType == 1 then -- 数字
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    elseif inputType == 2 then -- 邮箱
        inputLen = 40
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_EMAILADDR)
    else
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    end
	-- editBox:setText(getLang(""))
	editBox:setMaxLength(inputLen)
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	editBox:setFontColor(cc.c3b(255, 255, 255))
	editBox:setFontSize(20)
	editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	editNode:addChild(editBox)

	local function editCB(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- self.m_editOpen = true
		elseif tostring(pSender) == "ended" then
			
		elseif tostring(pSender) == "return" then
			
        elseif tostring(pSender) == "changed" then
            
            -- 输入内容改变时调用
            editBox:setFontColor(cc.c3b(255, 255, 255))
            editBox:setText(editBox:getText())

            if btn and editBox:getText() == "" then
                btn:setEnabled(false)
            end
            
            if sliderBar then
                sliderBar:setValue(editBox:getText())
            end
		end
	end
    editBox:registerScriptEditBoxHandler(editCB) 
    return editBox
end

function DragonBattleS8QuizBetController:initSliderBar(barNode, minNum, maxNum, editBox)
    barNode:removeAllChildren()
    --滑动条
    local thunmImg = CCLoadSprite:createSprite("huadongtiao1.png")
    local progImg = CCLoadSprite:createSprite( "huadongtiao2.png") 
    local bgImg =  CCLoadSprite:createSprite( "huadongtiao3.png") 
    progImg:setScaleY((barNode:getContentSize().height - 6) / progImg:getContentSize().height)
    bgImg:setContentSize(barNode:getContentSize())
    bgImg:setVisible(false)
    local controlSlider = cc.ControlSlider:create(bgImg,progImg,thunmImg)
    controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
    controlSlider:setPosition(CCPoint(barNode:getContentSize().width / 2,barNode:getContentSize().height / 2))
    controlSlider:setEnabled( true )
    controlSlider:setMinimumValue(minNum)
    controlSlider:setMaximumValue( tonumber(maxNum) )
    --注册
    local function valueChanged(pSender)
        if nil == pSender then
            return
        end           
        local pControl = pSender
        local changedInt = math.ceil(pControl:getValue())
        if editBox then
            editBox:setText(tostring(changedInt))
        end
    end
    controlSlider:addHandleOfControlEvent(valueChanged, 256) 
    barNode:addChild(controlSlider)
    return controlSlider
end

function DragonBattleS8QuizBetController:getDBS8ItemNum(itemId)
    local info = ToolController:call("getToolInfoByIdForLua",tonumber(itemId)) 
    local itemNum = info ==nil and 0  or info:call("getCNT")
    return itemNum
end

function DragonBattleS8QuizBetController:getQuizTimeConfig()
    local timeStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k11")
    if not string.isNilOrEmpty(timeStr) then
        self.quizTimeConfig = string.split(timeStr, ";")
    end
end

function DragonBattleS8QuizBetController:getQuizQuestionConfig()
    local questionStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k12")
    if not string.isNilOrEmpty(questionStr) then
        self.quizQuestionConfig = string.split(questionStr, ";")
    end
end


function DragonBattleS8QuizBetController:getQuizQ3Num()
    self.quizQ3Num = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", "k13")) or 1000
end

function DragonBattleS8QuizBetController:getQuizRate(rate)
    local rateNum = math.floor(rate * 100 + 0.5) / 100
    return string.format("%.2f", rateNum)  
end

return DragonBattleS8QuizBetController
