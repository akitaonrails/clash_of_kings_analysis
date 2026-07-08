--欢乐招财猫

local PreferredGiftPackView = class("PreferredGiftPackView", function()
  return PopupBaseView:call("create")
end)

local PreferredGiftPackCtl = require("game.activity.PreferredGiftPack.PreferredGiftPackCtl").getInstance()
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()

function PreferredGiftPackView:create()
  local view = PreferredGiftPackView:new()

 
	local path = "game.activity.PreferredGiftPack.PreferredGiftPackView_ui"
   Drequire(path):create(view, 7)
  if view:initView() == false then
    return nil
  end
  return view
end

function PreferredGiftPackView:initView()
    self:call("setModelLayerOpacity", 0)
    CCLoadSprite:call("loadDynamicResourceByName", "PreferredGiftPack_face")
    UIComponent:call("getInstance"):call("setMainUiState",true)
   self.ui.m_pLabelName:setString(PreferredGiftPackCtl:getActName())
   self.ui.m_pLabelDes:setString(getLang("177060"))
   
   self.m_current = {}
   
  local size =    self:getContentSize()
  local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))

   self.endTime = PreferredGiftPackCtl:getEndTime() - getTimeStamp()
    
   if self.endTime > 0 then 
     if self.entry then
      unscheduleLuaScriptFunc(self.entry)
      self.entry = nil
     end
     self.entry = scheduleLuaScriptFunc(self, self.updateTime)
   end 

   self.ui.m_pControlChange:setVisible(PreferredGiftPackCtl:isViewChangeButton())
   gNotifierCenter:listen("payment_finish_close_ui", self.buyPreferredGiftPackFinish, self)
   require("game.LiBao.ModifyLibaoMgrV1").getInstance():tryListenPayBack()

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_pLayerUnClose:registerScriptTouchHandler(onTouch)
    self.ui.m_pLayerUnClose:setTouchEnabled(true)
    
    self:initSpine("sk_PreferredGiftPack_tittle.json","sk_PreferredGiftPack_tittle.atlas","animation",self.ui.m_pNodeTitleSpine)
  return true
end

function PreferredGiftPackView:onClickClose()
    PopupViewController:call("removePopupView", self)
end 


function PreferredGiftPackView:onTouchBegan(x, y)
    -- dump("activityView:onTouchBegan ~~~~~~~~~~")
     self.touchPoint = ccp(x, y)
    return true
end

function PreferredGiftPackView:onTouchMoved(x, y)
    -- dump("activityView:onTouchMoved ~~~~~~~~~~")
  
end

function PreferredGiftPackView:onTouchEnded(x, y)
    -- dump("activityView:onTouchEnded ~~~~~~~~~~")
    local distance = ccpDistance(self.touchPoint, ccp(x,y))
    if distance > 10 then
        return
    end
   if (not isTouchInside(self.ui.m_pLayerUnClose,x, y)) then
		self:onClickClose()
	end
end


function PreferredGiftPackView:updateTime()
  --182078=剩余时间:{0}
  if self.endTime >= 0 then
    self.ui.m_time:setString(getLang("182078", CC_SECTOA(self.endTime)))
    self.endTime = self.endTime - 1
  else
    if self.entry then
      unscheduleLuaScriptFunc(self.entry)
      self.entry = nil
    end
  end
end


function PreferredGiftPackView:calculateCellPositions(n)
    local PARENT_WIDTH = 640  -- 父节点总宽度
    local CELL_WIDTH = 180    -- 单个 Cell 宽度
    
    -- 合法性校验
    if n ~= 1 and n ~= 2 and n ~= 3 then
        print("错误：仅支持 n=1、2、3")
        return {}
    end
    
    local positions = {}
    local totalCellWidth = CELL_WIDTH * n
    local totalGap = PARENT_WIDTH - totalCellWidth  -- 总间隙（父节点内的空白区域）
    local gapCount = n + 1  -- 间隙数量（左、中、右）
    local singleGap = totalGap / gapCount  -- 单个间隙宽度
    
    -- 计算每个 Cell 相对于父节点的 X 坐标（本地坐标）
    for i = 1, n do
        -- 相对于父节点的左边缘计算，父节点自身位置不影响此本地坐标
        local localX = singleGap * i + CELL_WIDTH * (i - 1)
        table.insert(positions, localX)
    end
    
    return positions
end

function PreferredGiftPackView:updatePreferredGiftPackGroup()
      self.ui.m_pNodeCenterRoot:removeAllChildren()
    --这里不展示 == 0的逻辑
    
      local priceGroupData = PreferredGiftPackCtl:getCurrGiftShowList()
      local count = #priceGroupData
      count = math.min(3,count)
      local posArr = self:calculateCellPositions(count)
      for index = 1, count do
 
         local  isAction = true 
         local data = priceGroupData[index]
         if  self.m_current[tostring(index)]  then 
              if self.m_current[tostring(index)].priceGroup == data.priceGroup and  self.m_current[tostring(index)].product_id == data.product_id then
                  isAction = false
              end
              self.m_current[tostring(index)].priceGroup = data.priceGroup
              self.m_current[tostring(index)].product_id = data.product_id
         else 
            self.m_current[tostring(index)] = {}
            self.m_current[tostring(index)].priceGroup = data.priceGroup
            self.m_current[tostring(index)].product_id = data.product_id
            isAction = true
         end
         
         local  cell = Drequire("game.activity.PreferredGiftPack.PreferredGiftPackCell"):create(index,data,isAction)
         cell:setPosition(posArr[index],0)
         self.ui.m_pNodeCenterRoot:addChild(cell)
      end 
     
      
end 



function PreferredGiftPackView:buyPreferredGiftPackFinish()
   Dprint("")
   
   	local function callback()
      local isUpDate = PreferredGiftPackCtl:checkGiftPackGroup()
      if isUpDate then 
          self.m_current = {}
      end
      if PreferredGiftPackCtl:isAllBuyed() then 
        self.ui.m_pNodeCenterRoot:removeAllChildren()
        self.ui.m_pNodeCenterRoot:setVisible(false)
        PreferredGiftPackCtl:seveGiftFinish()
        self:onClickClose()
      else
        self.ui.m_pControlChange:setVisible(PreferredGiftPackCtl:isViewChangeButton())
          self:updatePreferredGiftPackGroup()
      end 
        
	 end
   performWithDelay(self,callback,0.1)
    
   

end 

function PreferredGiftPackView:onButtonChange()
    self.m_current = {}
    PreferredGiftPackCtl:updateGiftPackGroup()
    self:updatePreferredGiftPackGroup()
end 

function PreferredGiftPackView:onPayFinished()
   PreferredGiftPackCtl:requestPreferredGiftData()
end 
function PreferredGiftPackView:onEnter()
  
     
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
  
    self:updatePreferredGiftPackGroup()
   
end
function PreferredGiftPackView:onExit()
   if self.entry then
    unscheduleLuaScriptFunc(self.entry)
    self.entry = nil
  end
   unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
   
end

function PreferredGiftPackView:onCleanup()
   gNotifierCenter:ignore("payment_finish_close_ui", self.buyPreferredGiftPackFinish, self)
   
    UIComponent:call("getInstance"):call("setMainUiState",false)
end 

function PreferredGiftPackView:initSpine(jsonName,atlasName,action,pNode,loop)
    
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath ..jsonName
    local atlas = dpath .. atlasName
    local isLoop = (loop == nil ) and  true  or loop 
    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            animationObj:setAnimation(0,action , isLoop)--初始状态都是待机
            if pNode then 
                pNode:addChild(animationObj) 
            end 
             
          return    animationObj  
        end
    end

    return nil 
end 
return PreferredGiftPackView
