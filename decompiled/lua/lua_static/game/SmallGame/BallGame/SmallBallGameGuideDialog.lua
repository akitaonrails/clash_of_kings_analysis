--小球游戏引导对话
local SmallBallGameGuideDialog = class('SmallBallGameGuideDialog', PopupBaseView)


function SmallBallGameGuideDialog:create(dialogId,callBack)
    local view = SmallBallGameGuideDialog.new()
    utils.getExtendClass( "Template_ui" ):create(view,"BallGameGuideDialog.ccbi",0,nil,true,{})
    if view:initView(dialogId,callBack) then
        return view
    end
end

function SmallBallGameGuideDialog:initView(dialogId,callBack)
    self:call('setModelLayerOpacity', 0)
    self:registerTouch()
    self:playTextAction(self.ui.m_lbDialog,getLang(dialogId))
    self.callBack = callBack
    return true
end


function SmallBallGameGuideDialog:registerTouch( ... )
    -- body
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(true)
end
function SmallBallGameGuideDialog:onTouchBegan(x, y)
    if  touchInside( self.ui.m_touchLayer, x, y) then
        self.isStart = true
        return true
    end
    return false
end
function SmallBallGameGuideDialog:onTouchEnded(x, y)
    if  self.isStart and touchInside( self.ui.m_touchLayer, x, y)  then
        if  self.callBack then
            self.callBack()
        end
        PopupViewController:call('removePopupView', self)
    end
end
function SmallBallGameGuideDialog:getBytes(str,idx)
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
function SmallBallGameGuideDialog:playTextAction(label,desc)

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
function SmallBallGameGuideDialog:onEnter()
end

function SmallBallGameGuideDialog:onExit()
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
     end
end

return SmallBallGameGuideDialog
