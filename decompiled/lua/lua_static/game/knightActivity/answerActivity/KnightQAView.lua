--@Description: 答题活动界面
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-27 14:30:56

local KnightQAView = class("KnightQAView",PopupBaseView)
---答题按钮
local KnightQABtn = class("KnightQABtn", cc.Node)


function KnightQAView:create( )
    local view = KnightQAView.new()
    Drequire("game.knightActivity.answerActivity.KnightQAView_ui"):create(view, 5)
  -- utils.getExtendClass( "Template_ui" ):create(view,"KnightQAView.ccbi",5,nil,true,{"onClickClose","onClickFaqBtn"})
    if view:initView() then
        return view
    end
end

function KnightQAView:initView( )
    self.ctl = require("game.knightActivity.answerActivity.KnightQAController"):getInstance()
   
    self.choiceBtns = {}
    self:registerTouch()
    self.btnheight = {145,145,105,85}
    return true
end

function KnightQAView:onEnter( )
  
    if not self.ctl.data.isOpening and self.ctl.data.joinTime <  self.ctl.data.joinLimit then
        self.ctl:reqStart()
    else
        self.ctl:reqPanelBaseData() 
    end
    registerScriptObserver(self, self.refreshView, "FestivalActKnightQAView_refresh") 
end

function KnightQAView:onExit( )
    if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
     end  
     unregisterScriptObserver(self, "FestivalActKnightQAView_refresh") 
end

function KnightQAView:getQuestion(id)
   id = tostring(id)
   if id == "" then return end
   local des =  CCCommonUtilsForLua:call("getPropByIdGroup", "k_question", id, "des")
   if des == "" then return end
   local chioce = {}
   local str =  CCCommonUtilsForLua:call("getPropByIdGroup","k_question", id, "des_choice")
   local chioceT = string.split(str,"|")
    if not table.isNilOrEmpty(chioceT) then
        for i = 1, #chioceT do
            local subStr = string.split(chioceT[i],";")
            if #subStr > 1 then
                chioce[tonumber(subStr[1])] = subStr[2]
            end
        end
    end
   local quest = {des = des,choice = chioce}
   return quest
end
function KnightQAView:refreshView( )
   
    if  self.ctl.rightAnswer then
       
        local answerBtn = self.choiceBtns[tonumber(self.ctl.rightAnswer.index)]
        if answerBtn then
            answerBtn:refreshBtn({isRight = self.ctl.rightAnswer.isRight})
            self.ctl.rightAnswer = nil
            --选择答案后延时0.2 秒刷新
            runTimeDelayFunc(self, function ()
                self:refreshView()
            end, 1)
            return
        end
    end
  
    local data =  self.ctl.data
    if not data then return end
    
  
    self.ui.m_lbpro:setString(getLang("681972",data.index + 1,data.totalSize))
    self.ui.m_lbRight:setString(getLang("681973",self.ctl.rightCount))

    self.ui.m_nodeOpen:setVisible(data.isOpening)
    self.ui.m_nodeFinish:setVisible(not data.isOpening)
    if not data.isOpening  then
       --答题结束
      
       self.ui.m_lbEndScore:setString(getLang("681940",self.ctl.score ))

        return
    end

    self.ui.m_lbScore:setString(getLang("681940",self.ctl.score))

    --回答按钮-------------
    self.questionIndex = data.index
    local question = self:getQuestion(data.questionId)
   
    if not question then return end
  
    self.ui.m_lbDesc:setString(getLang(question.des))
   
    local size = self.ui.m_nodeBtns:getContentSize()
    --question.choice = {670042,670042}
    local len = #question.choice
  
    local btnHeight = self.btnheight[len]
   local realH = btnHeight + btnHeight*0.25
    local posy = realH
   
    self.choiceBtns = {}
    self.ui.m_nodeBtns:removeAllChildren()
    for i,v in ipairs(question.choice) do
       
       
        local quest = {title = v,size = cc.size(size.width,btnHeight)}
        local btn = KnightQABtn:create(quest)
        self.ui.m_nodeBtns:addChild(btn)
        btn:setTag(i)
        btn:setPosition(0,size.height - posy)
        self.choiceBtns[i] = btn
        posy = posy + realH
    end
 
    self.ui.m_nodeBtns:setTouchEnabled(true)
    if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
     end   

    if data.overTime and data.overTime > getTimeStamp() then
        if self.entry1 then
            self:getScheduler():unscheduleScriptEntry(self.entry1)
            self.entry1 = nil
         end   
        self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:onUpdateTime(dt)
            end, 1, false))
        self:onUpdateTime(0)
    else
        self.ui.m_lbTime:setString(getLang("681942","00:00"))   
        self.ctl:reqPanelBaseData() 
    end 
end
function KnightQAView:onUpdateTime(dt)
    local leftTime = self.ctl.data.overTime - getTimeStamp()
    if leftTime > 0 then
       self.ui.m_lbTime:setString(getLang("681942",CC_SECTOA(leftTime)))
    else
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
        self.ui.m_lbTime:setString(getLang("681942","00:00"))   
        self.ctl:reqPanelBaseData() 
    end
end
function KnightQAView:registerTouch( ... )
    -- body
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
           
			if  self.ui.m_nodeBtns:isVisible(true) and touchInside(self.ui.m_nodeBtns, x, y) then
				return true
			  end 		
			 return false
        elseif eventType == "ended" then
            self.ui.m_nodeBtns:setTouchEnabled(false)
            for i = 1,  #self.choiceBtns do
                if  self.choiceBtns[i]:isVisible(true) and touchInside(self.choiceBtns[i], x, y) then
                  if self.questionIndex > -1 then
                   
                        self.ctl:reqAnswer( self.questionIndex,self.choiceBtns[i]:getTag())
                    end
                end
            end
           
        end
     end    
     self.ui.m_nodeBtns:registerScriptTouchHandler(touchHandle)
     self.ui.m_nodeBtns:setTouchEnabled(true)
     self.ui.m_nodeBtns:setSwallowsTouches(true)  
  end


function KnightQAView:onClickClose()
    self.ctl:reqPanelBaseData() 
    PopupViewController:call("goBackPopupView")
end

--FAQ
function KnightQAView:onClickFaqBtn( )
    
end
--------------------按钮---------------------

function KnightQABtn:create(data)
    local view = KnightQABtn.new(data)
    utils.getExtendClass( "Template_ui" ):create(view,"KnightQABtn.ccbi",0,data.size)
     --CCBLoadFile('KnightQABtn', view)
    if view:initView(data) then
        return view
    end
end
function KnightQABtn:initView(data)
  
    self.ui.m_titleTxt:setString(getLang(data.title))
  
    self:refreshBtn(data)
  
    return true
end
function KnightQABtn:refreshBtn(data)
   
    for i = 1,  2 do
       
       self.ui["m_sprNo"..i]:setVisible(data.isRight and  data.isRight ~= "1")
       self.ui["m_sprYes"..i]:setVisible(data.isRight and data.isRight == "1")
       
    end

end


return KnightQAView