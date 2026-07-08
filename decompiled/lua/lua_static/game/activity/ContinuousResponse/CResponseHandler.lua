local CResponseHandler = class("CResponseHandler")

local pressCount = 3

local factorStep = 0.2 --次数增量
local MinTime = 0.05
function CResponseHandler:create(params)
	MyPrint("CResponseHandler:create")
    local view = CResponseHandler.new()
	if view:initView(params) == false then
		return nil
	end
  	return view
end


function CResponseHandler:initView( params )
	self.m_obj = params.obj -- 需要响应的对象
	self.clickBtn = params.clickBtn -- 响应按钮 --这里目前只支持button
	self.m_continuou_data = params.continuou_data -- 连点次数
	self.m_longPress_data = params.longPress_data -- 长按时间
	self.upgradeClickNum = 0
	self.isLongPressing = false
    self.longPressCount = 0 --每次连续点击发生请求的次数
    self.viewCount = params.continuou_data.viewCount or pressCount
    self.m_moduleType = params.moduleType --模块类型
    self.jumpCheckCD = params.jumpCheckCD or false  --是否跳过checkcd
    self.dsTime = 0.3
    self.updateDs = true
    if params.dsTime then
        self.dsTime = params.dsTime
        self.m_originDsTime = params.dsTime
        self.updateDs = false
    end
    self.lastTime =  os.clock() -- 上一次响应时间
    self.key = params.key
    self.key2 = params.key2
    return true 
end


function CResponseHandler:getLongPressState()
    return self.isLongPressing
end 
--
function CResponseHandler:openCResponseHandler()
     if self:checkLongPressOpen() then
        self.m_touchIdx = 1
        self.m_obj.touchType = 2
        self:schedulePressNum()
        self:schedulePressLong()
    end
end

function CResponseHandler:closeCResponseHandler()
     self.m_touchIdx = 0
	 self.m_obj.touchType = nil
     
     local longPressCount  = self.longPressCount

     if longPressCount > 0 then --发送BI
         LogController:postEventLog("BI_CLICKRESPOSE_LONGPRESS", {uid=PlayerInfoController:getUid(), time=getTimeStamp(),count =tostring(longPressCount)  ,type =  tostring(self.m_moduleType) })
     end 
end

function CResponseHandler:checkLongPressOpen()
    if self.key then
        return CCCommonUtilsForLua:isFunOpenByKey(self.key) 
    end
    return CCCommonUtilsForLua:isFunOpenByKey("long_press_operation_2") 
end

function CResponseHandler:checkSpeedPressOpen()
    if self.key2 then
        return CCCommonUtilsForLua:isFunOpenByKey(self.key2) 
    end
    return CCCommonUtilsForLua:isFunOpenByKey("long_press_operation_boost") 
end

function CResponseHandler:refreshClickNum()
	 if self:checkLongPressOpen() and not self.isLongPressing then
        self.upgradeClickNum = self.upgradeClickNum + 1
    end
    
end 

--每个模块有自己的判断是否需要发送协议，如果不满足条件 下一次就会停止，实际次数是这个次数 -1
function CResponseHandler:refreshRequestNum()
    self.longPressCount = self.longPressCount + 1
end 

    
 --LogController:postEventLog("BI_KINGDOM_BIOGRAPHY_LONGPRESS", {uid=PlayerInfoController:getUid(), time=getTimeStamp(), bookType=self.bookType, cardIndex=self.cardIndex, difLv=difLv,type = 1})

function CResponseHandler:schedulePressNum()
    if not self.m_numEntryId then
        self.m_numEntryId = self.m_obj:getScheduler():scheduleScriptFunc(function(dt) 
            if not tolua.isnull(self) then
                self:unschedulePressNum()
            end
        end, self.m_continuou_data.time or 1, false)
    end
end

function CResponseHandler:unschedulePressNum()
   -- self.upgradeClickNum = 0
	if self.m_numEntryId then
		self.m_obj:getScheduler():unscheduleScriptEntry(self.m_numEntryId)
		self.m_numEntryId = nil
	end
end

function CResponseHandler:schedulePressLong()
	self:unschedulePressLong()
	self.m_pressEntryId = self.m_obj:getScheduler():scheduleScriptFunc(function(dt) 
		if not tolua.isnull(self.m_obj) then
            self.isLongPressing = self.m_touchIdx ~= 0

            if self.isLongPressing  then 
                self.longPressCount = 0
                self.dsTime = 0.3
                if not self.updateDs then
                    self.dsTime = self.m_originDsTime
                end
                --Dprint("#dsTime = "..self.dsTime)
            end 
         
            self:unschedulePressLong()
        end
	end, self.m_longPress_data.time or 0.5, false)
end

function CResponseHandler:unschedulePressLong()
	if self.m_pressEntryId then
		self.m_obj:getScheduler():unscheduleScriptEntry(self.m_pressEntryId)
		self.m_pressEntryId = nil
	end
end


function CResponseHandler:unscheduleRootUpdate()
	  if self.m_cResponseId then
		self.m_obj:getScheduler():unscheduleScriptEntry(self.m_cResponseId)
		self.m_cResponseId = nil
	end
end

function CResponseHandler:onEnter()
    self:unscheduleRootUpdate()
    if self:checkSpeedPressOpen() then 
        self.m_cResponseId = self.m_obj:getScheduler():scheduleScriptFunc(function(dt) self:cResponseUpdate(dt) end, 0.05, false)
    else 
         self.m_cResponseId = self.m_obj:getScheduler():scheduleScriptFunc(function(dt) self:cResponseUpdate(dt) end, 0.3, false)
    end 
   
end

function CResponseHandler:onExit()
	self:unschedulePressLong()
	self:unschedulePressNum()
    self:unscheduleRootUpdate()
  
end


function CResponseHandler:cResponseUpdate(dt)
    -- 连点提示
   -- Dprint("@@@@@ upgradeClickNum = "..self.upgradeClickNum)
    if self.upgradeClickNum >= self.viewCount then
        self:unschedulePressNum()
        self.upgradeClickNum = 0
        local pNode = self.clickBtn:getParent()
        local isShow = true
        if not self.jumpCheckCD then
            isShow = CResponseManager:getInstance():checkCDTimeEnd(self.m_moduleType)
        end
        local tipNode = Drequire("game.CommonPopup.LongPressTipNode"):create({content="53109801", contentShowTime= 1, moduleType = self.m_moduleType})
        if tipNode and isShow then
            local px,py = self.clickBtn:getPosition()

            local offest = self.m_continuou_data.offest or cc.p(0, 0)
            tipNode:setPosition(cc.p(px + offest.x, py + offest.y))
            pNode:addChild(tipNode)
        end
    end

    if self.isLongPressing  then

        if self:checkSpeedPressOpen() then 
        
            self.isLongPressing = self.m_touchIdx ~= 0
            local dtime = os.clock() - self.lastTime
          --  Dprint("@@@@@@dsTime = "..self.dsTime.." dtime = "..dtime)
            if  self.isLongPressing  and  self.m_longPress_data.requestCallback  and  dtime >= self.dsTime then 
                self.m_longPress_data.requestCallback()
                self.lastTime = os.clock()
                if self.updateDs then
                    self:updateDsTime()
                end
            end 
        else 
            if  self.isLongPressing  and  self.m_longPress_data.requestCallback  then 
                self.m_longPress_data.requestCallback()
            end 
        end
    end
end

function CResponseHandler:updateDsTime()
 --   local  ls = self.longPressCount * factorStep
    local  ls =  factorStep
    self.dsTime = self.dsTime /(ls + 1)
    self.dsTime = math.max(self.dsTime, MinTime)
  --  Dprint("&&&&&&&updateDsTime dsTime = "..self.dsTime)
end
return CResponseHandler