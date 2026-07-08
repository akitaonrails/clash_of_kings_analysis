-- 骑士任务 积分面板

local KnightTaskScoreNode = class("KnightTaskScoreNode",cc.Node)

function KnightTaskScoreNode:ctor(ctl,viewSize)
	
    utils.getExtendClass( "Template_ui" ):create(self,"KnightTaskScoreNode.ccbi",0,viewSize,true,nil)
    self:initNode(ctl)
end

function KnightTaskScoreNode:initNode(ctl )
    self.ctl = ctl
    self.ui.m_lbTitle:setString(getLang("107500"))
   
end
function KnightTaskScoreNode:refreshUI( ... )
	-- body
   
   if not self.taskNode then
   	  self.taskNode = Drequire("game.knightActivity.task.KnightTaskLayer"):create( self.ui.m_nodeTask:getContentSize(), self.ctl.taskData)
      self.ui.m_nodeTask:addChild( self.taskNode)
    else
      self.taskNode:refreshUI(self.ctl.taskData)
   end
   if not self.ctl:checkOpen() then
      self.ui.m_timeLabel:setString(getLang("45000723"))
   end
 
end
function KnightTaskScoreNode:onEnter( ... )
    self:registerUpdate()
	  registerScriptObserver(self,self.refreshUI,"KnightTaskLayer_refresh")	
end
function KnightTaskScoreNode:onExit( ... )
    self:unregisterUpdate()
	  unregisterScriptObserver(self,"KnightTaskLayer_refresh") 
end

function KnightTaskScoreNode:registerUpdate( )
  if self.m_entryId then
      self:unregisterUpdate()
  end
--   self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
  self.m_entryId = scheduleLuaScriptFunc(self, self.update)
  self:update()
end

function KnightTaskScoreNode:unregisterUpdate( )
  if self.m_entryId then
    --   self:getScheduler():unscheduleScriptEntry(self.m_entryId)
      unscheduleLuaScriptFunc(self.m_entryId)
      self.m_entryId = nil
  end
end

function KnightTaskScoreNode:update(t)
    local lessTime = self.ctl:getEndTime() - getTimeStamp()
    if lessTime >= 0 then
        self.ui.m_timeLabel:setString(getLang("45000722",CC_SECTOA(lessTime)))
    else
        self:unregisterUpdate()
        self.ui.m_timeLabel:setString(getLang("45000723"))
    end
end

return KnightTaskScoreNode