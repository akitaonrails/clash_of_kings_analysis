---黎明酒馆界面
local FestivalActDawnTavernNode = class("FestivalActDawnTavernNode", cc.Layer)
function FestivalActDawnTavernNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName", "FestivalDawnTavern_face")

	ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActDawnTavernNode_ui"
	Drequire(ccb_ui):create(self, 0)
    self.controller = require("game.FestivalActivities.FestivalActDawnTavernCtr").getInstance()
   
	self.actId = actId
  
end

function FestivalActDawnTavernNode:create(actId, ccb_ui)
	local node = FestivalActDawnTavernNode.new(actId, ccb_ui)
	if node:initNode() then return node end

end

function FestivalActDawnTavernNode:initNode( )
    self.errorDialogStr = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1"),";")
   --self.errorDialogStr = {"671457","671458","671459","671461"}
    self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
    self.ui.m_btnHelp:setVisible(self.desc ~= "")
    self.urls = self:getUrls()
    self.controller:reqData(self.actId)
    self:createEditBox(self.ui.m_nodeEditBox)
    ----随机对话 不发协议
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    --para2="111,222|imcok,im joker"
    local temp = string.split(para2,"|")
    self.randomDialog = {}
    if not table.isNilOrEmpty(temp) then
        for i, v in ipairs(temp) do
            local desc = string.split(v,",")
            if not self.randomDialog[desc[1]] then
                self.randomDialog[desc[1]] = desc[2]
            end
        end
    end
    return true
end
function FestivalActDawnTavernNode:getBytes(str,idx)
     --字符转ASCII码->字节数
    if not str then
       return 0
    end
    local code = string.byte(str, idx)
    if code < 127 then
       return 1
    elseif code <= 223 then
       return 2
    elseif code <= 239 then
       return 3
    elseif code <= 247 then
       return 4
    else
    -- 讲道理不会走到这里^_^
       return 0
    end
end
--文字打字机效果
function FestivalActDawnTavernNode:playTextAction(label,desc,time)
   if not CCCommonUtilsForLua:isFunOpenByKey("dawn_tavern_update") then
      label:setString(desc)
      return
   end
   local index = 1  
   local endIndex = 1               
   local len = string.len(desc)
   local function update(dt) 
           if index > len then
                self:getScheduler():unscheduleScriptEntry(self.entry)
                self.entry = nil
            else
                endIndex = index + self:getBytes(desc,index) -1
                local str = string.sub(desc,1,endIndex)
                label:setString(str)
                index = endIndex + 1
            end
    end
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 0.08, false)
   
end

function FestivalActDawnTavernNode:createEditBox(parent)
    --文本框
    local img = CCLoadSprite:call("createScale9Sprite",  "limingjiuguan_shurukuang.png")  
    img:setAnchorPoint(0.5, 0.5)
    self.editBox = cc.EditBox:create(parent:getContentSize(), img)  --输入框尺寸，背景图片
    self.editBox:setPosition(parent:getContentSize().width / 2,parent:getContentSize().height / 2)
    self.editBox:setAnchorPoint(cc.p(0.5,0.5))
    self.editBox:setMaxLength(200)
    self.editBox:setFontSize(tonumber(18))
    self.editBox:setFontColor(cc.c3b(255,255,255))
    self.editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    --self.editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    local function editCB (strEventName,pSender)
       if tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
            local actData = self.controller:getData(self.actId)
             if  actData  then 
                local isEnabled =  self:getIsOpen() and actData.errorNum < actData.errorMax
               if not isEnabled then
                   LogController:postEventLog("log_DawnTavernAct", {tag = "edit",uid = PlayerInfoController:getUid(), time=getTimeStamp()})
                  
                end
             end
 
        end
    end

    self.editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
 
    parent:addChild(self.editBox)
end

function FestivalActDawnTavernNode:refreshUI(ref)
    if ref then
        local tbl = dictToLuaTable(ref)
		if tbl.activityId ~= self.actId then return end
    end
     local actData = self.controller:getData(self.actId)
     if not actData then return end
    
     local isopen = self:getIsOpen()
    
     self.ui.m_nodeNone:setVisible(not isopen)
     self.ui.m_nodeTalk:setVisible(isopen)
    
     self.ui.m_btnTalk:setEnabled(isopen and actData.errorNum < actData.errorMax)
     if not isopen then return end
     --酒馆开启
     self.ui.m_node1:setVisible(actData.errorNum < actData.errorMax)
     self.ui.m_node2:setVisible(false)
     self.ui.m_sprGray2:setVisible(false)
     self.ui.m_sprGray1:setVisible(false)
    
     if actData.state then
        --对话后界面更新
        if actData.state == 2 then
            --对话失败
            if actData.errorNum  > 0 and actData.errorNum <= actData.errorMax then
                --小丑对话错误数据
                self:playTextAction(self.ui.m_lbTalk1, getLang(self.errorDialogStr[actData.errorNum]))
                --self.ui.m_lbTalk1:setString(getLang(self.errorDialogStr[actData.errorNum]))
                if actData.errorNum == actData.errorMax then
                     --小丑对话错次数达到最大,触发朱迪斯剧情
                    self:playZhudisi()
                end
            
             end
        elseif actData.state < 2 then
            -- 对话成功 0 成功 1重复
            if self.randomDialog[self.lastText] and  actData.state == 0 then
                --兑换码
                self:playTextAction(self.ui.m_lbTalk1,self.randomDialog[self.lastText])
                self.lastText = ""
                return
            end
            local successDialog = {"671462","671463"}
            local successText = successDialog[actData.state + 1 ] or ""
            self:playTextAction(self.ui.m_lbTalk1, getLang(successText))
            --self.ui.m_lbTalk1:setString(getLang(successText))
        end
    else
        if actData.errorNum < actData.errorMax then
            --开场白
            self:playTextAction(self.ui.m_lbTalk1, getLang("671456"))
            --self.ui.m_lbTalk1:setString(getLang("671456"))
         elseif  actData.errorNum >= actData.errorMax then
            self.ui.m_nodeNone:setVisible(true)
         end
    end
    
end

-- 朱迪斯剧情
function FestivalActDawnTavernNode:playZhudisi()
     -- 延迟几秒进入无人状态
     self.ui.m_nodeNone:setVisible(false)
     self.ui.m_node1:setVisible(true)
     self.ui.m_node2:setVisible(false)
     self.ui.m_sprGray2:setVisible(true)
     local delayTime1 = cc.DelayTime:create(2)
     local delayTime = cc.DelayTime:create(3)
     local callFunc1 = cc.CallFunc:create(function ()
        self.ui.m_node1:setVisible(false)
        self.ui.m_node2:setVisible(true)
        self:playTextAction(self.ui.m_lbTalk2, getLang("671460"))
       
        self.ui.m_sprGray2:setVisible(false)
        self.ui.m_sprGray1:setVisible(true)
    end)
     local callFunc = cc.CallFunc:create(function ()
          self.ui.m_nodeNone:setVisible(true)
          self.ui.m_nodeTalk:setVisible(false)
          self.ui.m_btnTalk:setEnabled(false)
         
          
     end)
     local sequence = cc.Sequence:create(delayTime1,callFunc1,delayTime,callFunc)
     self:runAction(sequence)
end
---酒馆是否开启
function FestivalActDawnTavernNode:getIsOpen()
    local actData = self.controller:getData(self.actId)
    if not actData then return end
    local tomorrowTime = GlobalDataCtr.getTomorrowTime()
    local today = os.date("*t") 
    local todayTime = os.time({year=today.year, month=today.month, day=today.day, hour=0,min=0,sec=0}) 
    
    local startTime = todayTime + actData.startTime*60
    local endTime = todayTime + actData.endTime*60
    local now = getTimeStamp()
   
    if now >= startTime and now < endTime then
       return true
    end
    return false
      
end

function FestivalActDawnTavernNode:onClickTalk()
  
    local text = self.editBox:getText()
   
    if text == "" then 
        LuaController:flyHint("","",getLang("112103"))
        return
    end
    --对话打点
    LogController:postEventLog("log_DawnTavernAct", {tag = "talk",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
    -- if self.randomDialog[text] then
    --     self:playTextAction(self.ui.m_lbTalk1,self.randomDialog[text])
    --     self.editBox:setText("")
    --     return
    -- end
    self.lastText = text
    self.ui.m_btnTalk:setEnabled(false)
    self.controller:reqReward(self.actId,text)
   
    self.editBox:setText("")
end

function FestivalActDawnTavernNode:onFestivalActMainCellTouched(ref)
    if ref and self.editBox then
        local data = dictToLuaTable(ref)
        if data and data.activityId ~= self.actId then
            self.editBox:setText("")
        end
       
    end
end
function FestivalActDawnTavernNode:onClickDetailBtn( ... )
    local param  = not table.isNilOrEmpty(self.urls) and {urlsType = self.urls,tip = "52045141"} or nil
    
	local view = Drequire("game.FestivalActivities.FestivalActDawnTavernExplainView"):create(getLang(self.desc),param)
	PopupViewController:addPopupView(view)
    
	
end
--刷选展示的url
function FestivalActDawnTavernNode:getUrls()
    local url = {}
    local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
	--para3 = "DawnTavernURL1,DawnTavernURL1,DawnTavernURL1"
    if para3 == "" then return url end
    local urlStr = string.split(para3,",")
    local para4 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para4")
    
    --para4 = "1;cn|all|0;CN"  -- all 所有国家都显示，1展示国家 0 不展示国家
    local coutryStr = string.splitNSep(para4,"|;")
    local regCountry = GlobalDataCtr.getRegCountry() 
	local len =   #urlStr
    if #coutryStr == #urlStr then
        for i = 1, len do
			local falg = coutryStr[i][1]
			if falg == "all" then
				table.insert(url,urlStr[i])
			end
			local countrys = coutryStr[i][2]
			if countrys and countrys ~= "" then
				 local result = string.find(countrys,regCountry)
				 if (falg == "1" and result ) or(falg == "0" and result == nil) then
					table.insert(url,urlStr[i])
				 end
			end
		end 
    end
    return url
   
end
function FestivalActDawnTavernNode:onEnter( )
    registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA") 
    registerScriptObserver(self, self.onFestivalActMainCellTouched, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
end

function FestivalActDawnTavernNode:onExit( )
   unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
   unregisterScriptObserver(self, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
   if  self.entry then
      self:getScheduler():unscheduleScriptEntry(self.entry)
      self.entry = nil
   end
  
end




return FestivalActDawnTavernNode