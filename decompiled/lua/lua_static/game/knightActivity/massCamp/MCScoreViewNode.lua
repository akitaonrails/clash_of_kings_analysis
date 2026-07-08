--@Description: 进击营地积分界面node
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-08 14:26:24

local MCScoreViewNode = class("MCScoreViewNode",cc.Node)

function MCScoreViewNode:ctor(ctl,viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"KnightActMCScoreViewNode.ccbi",0,viewSize,true,{"onClickJoinBtn","onClickSearchBtn","onSubClick","onAddClick"})
    self:initNode(ctl)
end

function MCScoreViewNode:initNode(ctl )
    self.ctl = ctl
    self.maxNum = 5
    self.chooseLv = 1
    self.ui.m_maxLabel:setString("/"..self.maxNum)
    self.ui.m_pLabelTTF127:setString(getLang("650293"))
    self.ui.m_tipsLabel:setString(getLang(self.ctl:getk2()))
    self:initUI() --注册控件
    self:addSpine() --添加营地动画
    self:refreshUI()
end

function MCScoreViewNode:initUI()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_joinBtn, getLang("681963"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_searchBtn, getLang("681964"))
    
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
    self.m_editBox:setPlaceHolder(tostring(self.chooseLv))
	self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    self.ui.m_editNode:addChild(self.m_editBox)

    --滑动条
    local thunmImg = CCLoadSprite:createSprite("huadongtiao1.png")
    local progImg = CCLoadSprite:createSprite( "huadongtiao4.png") 
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "huadongtiao3.png")
    m_sliderBg:setContentSize(self.ui.m_sliderNode:getContentSize())
    m_sliderBg:setVisible(false)
    self.m_controlSlider = CCSliderBar:call("createSlider",m_sliderBg,progImg,thunmImg) 
	self.m_controlSlider:call("setProgressScaleX", 270 / progImg:getContentSize().width)
	self.m_controlSlider:setAnchorPoint(CCPoint(0.5, 0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_sliderNode:getContentSize().width / 2,self.ui.m_sliderNode:getContentSize().height / 2))
	self.m_controlSlider:setEnabled(true)
	self.m_controlSlider:setMinimumValue(0.0)
	self.m_controlSlider:setMaximumValue(1.0)
    self.m_controlSlider:call("setLimitMoveValueEx", 10)
    
    --注册
  	local function valueChanged(pSender) self:moveSlider() end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
    self.ui.m_sliderNode:addChild(self.m_controlSlider)

    if not self.ctl:checkOpen() then
        self.ui.m_timeLabel:setString(getLang("45000723"))
    end
end

function MCScoreViewNode:addSpine( )
    self.ui.m_spineNode:removeAllChildren()
    local para3= self.ctl:getk1()
    -- local para3 = "SuperCamp_face;sk_SuperCamp_face_out.json;sk_SuperCamp_face_out.atlas;dj;0,50;1;skinparticle/"
    local data = string.split(para3,";")
    CCLoadSprite:call("loadDynamicResourceByName", data[1])
    if next(data) ==nil or #data < 6 then return end
    local dpath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = dpath .. data[7]..data[2] 
    local atlas = dpath .. data[3] 
  
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        
        if animationObj then          
            animationObj:setAnimation(0, data[4], true)
            local pos = string.split(data[5],",")
            animationObj:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
            animationObj:setScale(tonumber(data[6]))
            self.ui.m_spineNode:addChild(animationObj)
        end
    end
end

function MCScoreViewNode:refreshUI()
    self.m_editBox:setText(tostring(self.chooseLv))

    local percent = 0
    if self.maxNum == 0 then
        percent = 1
    else
        percent = self.chooseLv / self.maxNum
    end

    self.invalidSliderMove = true
    self.m_controlSlider:call("setValueForLua", percent)
    self.invalidSliderMove = false
    self.ui.m_levelLbl:setString(getLang("108634")..":"..self.chooseLv)
end

function MCScoreViewNode:editBoxEvent()
    self.chooseLv = math.floor(atoi(self.m_editBox:getText()))
    self:checkLimit()
    self:refreshUI()
end

function MCScoreViewNode:moveSlider()
    if self.invalidSliderMove then 
        self.invalidSliderMove = false
        return
    end
    local percent = self.m_controlSlider:call("getValueForLua")
    self.chooseLv = math.floor(self.maxNum * percent)
    if self.chooseLv < 1 then self.chooseLv = 1 end
    self.m_editBox:setText(tostring(self.chooseLv))
    self.invalidSliderMove = true
    self.m_controlSlider:call("setValueForLua", self.chooseLv/self.maxNum)   
    self.ui.m_levelLbl:setString(getLang("108634")..":"..self.chooseLv) 
end

function MCScoreViewNode:checkLimit()
    if self.chooseLv < 1 then self.chooseLv = 1 end
    if self.chooseLv > self.maxNum then self.chooseLv = self.maxNum end
end

function MCScoreViewNode:onAddClick()
    self.chooseLv = self.chooseLv + 1
    self:checkLimit()
    self:refreshUI()
end

function MCScoreViewNode:onSubClick()
    self.chooseLv = self.chooseLv - 1
    self:checkLimit()
    self:refreshUI()
end

--@desc:快速集结
function MCScoreViewNode:onClickJoinBtn()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceWarView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

--@desc:搜索并跳转
function MCScoreViewNode:onClickSearchBtn()    
    self.ctl:findCampIndexAndGo(self.chooseLv)
    PopupViewController:call("removeAllPopupView")
end

function MCScoreViewNode:onEnter()
    self:registerUpdate()
end

function MCScoreViewNode:onExit()
    self:unregisterUpdate()
end

function MCScoreViewNode:registerUpdate( )
    if self.m_entryId then
        self:unregisterUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
  end
  
  function MCScoreViewNode:unregisterUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
  end
  
  function MCScoreViewNode:update(t)
      local lessTime = self.ctl:getEndTime() - getTimeStamp()
      if lessTime >= 0 then
          self.ui.m_timeLabel:setString(getLang("45000722",CC_SECTOA(lessTime)))
      else
          self:unregisterUpdate()
          self.ui.m_timeLabel:setString(getLang("45000723"))
      end
  end

return MCScoreViewNode