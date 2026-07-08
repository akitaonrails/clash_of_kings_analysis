local AutoQueueItemCell = class("AutoQueueItemCell", cc.TableViewCell)

function AutoQueueItemCell:create()
    local cell = AutoQueueItemCell.new()
    Drequire("game.autoQueue.AutoQueueItemCell_ui"):create(cell, 0)
    return cell
end

function AutoQueueItemCell:ctor()
    self.ctrl = require("game.autoQueue.AutoQueueController").getInstance()
end

function AutoQueueItemCell:refreshCell(info, idx)
    self.info = info
    self.itemId = info.itemId
    self.chooseNum = info.chooseNum
    self.maxNum = info.maxNum
    self.ui.m_itemNode:removeAllChildren()
    LibaoCommonFunc.createDataItemTouchNode(
        {
            itemData = {
                            type = 0,
                            itemId = atoi(self.itemId),
                        },
            iconNode = self.ui.m_itemNode,
            iconSize = 68,
            beTouch = true,
        }
    )

    self.ui.m_editNode:removeAllChildren()
    --文本框
	local img = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")  
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.ui.m_editNode:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_editNode:getContentSize().width / 2,self.ui.m_editNode:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5, 0.5))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(255, 255, 255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
	local function editCB (strEventName, pSender)
		if tostring(pSender) == "return" then
			self:editBoxEvent()
		end
    end
    self.m_editBox:setPlaceHolder(tostring(self.chooseNum))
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
	self.m_controlSlider:call("setProgressScaleX", 190 / progImg:getContentSize().width)
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5, 0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_barNode:getContentSize().width / 2,self.ui.m_barNode:getContentSize().height / 2))
	self.m_controlSlider:setEnabled(true)
	self.m_controlSlider:setMinimumValue(0.0)
	self.m_controlSlider:setMaximumValue(1.0)
    self.m_controlSlider:call("setLimitMoveValueEx", 5)
    
    --注册
  	local function valueChanged(pSender) self:moveSlider() end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
    self.ui.m_barNode:addChild(self.m_controlSlider)
    
    self:refreshUI()
end

function AutoQueueItemCell:onEnter()
    registerScriptObserver(self, self.correctNum, "AUTO_QUEUE_CORRECT")
end

function AutoQueueItemCell:onExit()
    unregisterScriptObserver(self, "AUTO_QUEUE_CORRECT")
end

function AutoQueueItemCell:executeCb()
    if self.info.correctCb then 
        self.info.correctCb(self.itemId, self.chooseNum)
    end

    self:refreshUI()
end

function AutoQueueItemCell:refreshUI()
    self.m_editBox:setText(tostring(self.chooseNum))

    local percent = 0
    if self.maxNum == 0 then
        percent = 1
    else
        percent = self.chooseNum / self.maxNum
    end

    self.invalidSliderMove = true
    self.m_controlSlider:call("setValueForLua", percent)
    self.invalidSliderMove = false
end

function AutoQueueItemCell:correctNum(obj)
    if obj then
        local data = dictToLuaTable(obj)
        if data.itemId == self.itemId then
            self.chooseNum = atoi(data.correctNum)
            self:refreshUI()
        end
    end
end

function AutoQueueItemCell:editBoxEvent()
    self.chooseNum = math.floor(atoi(self.m_editBox:getText()))
    self:checkLimit()
    self:executeCb()
end

function AutoQueueItemCell:moveSlider()
    if self.invalidSliderMove then return end
    local percent = self.m_controlSlider:call("getValueForLua")
    self.chooseNum = math.ceil(self.maxNum * percent)
    self:executeCb()
end

function AutoQueueItemCell:checkLimit()
    if self.chooseNum < 0 then self.chooseNum = 0 end
    if self.chooseNum > self.maxNum then self.chooseNum = self.maxNum end
end

function AutoQueueItemCell:onAddClick()
    self.chooseNum = self.chooseNum + 1
    self:checkLimit()
    self:executeCb()
end

function AutoQueueItemCell:onSubClick()
    self.chooseNum = self.chooseNum - 1
    self:checkLimit()
    self:executeCb()
end

return AutoQueueItemCell