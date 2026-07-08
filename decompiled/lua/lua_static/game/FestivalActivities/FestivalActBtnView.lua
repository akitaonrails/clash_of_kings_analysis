-- BTNS TableView
local FestivalActBtnView = class("FestivalActBtnView")
local FestivalActMainBtn = class("FestivalActMainBtn", function()
    return CCTableViewCell:new() 
end)
--createBtnTB
--@param parent tableview父节点
--@param data  tableview数据{name按钮名字，getRed红点函数，endTime倒计时结束时间}
--@param touchCellFunc 点击tableview按钮回调
--@param otherParam = {
--                      btnCCB  --按钮ccb 
--                      direction 活动方向 默认是0 横向
--                     } 
function FestivalActBtnView:createBtnTB( parent,data,touchCellFunc,otherParam)
  if not parent or table.isNilOrEmpty(data) then
     return
  end

  local listViewSize = parent:getContentSize()
  local function touchFunc(cell)
          if not cell then
             return
          end
          local idx = cell:getIdx() + 1
          if  self.curIdx == idx then
             return
          end
          if data[self.curIdx] then
             data[self.curIdx].isSelect = false
          end
          if data[idx] then
             data[idx].isSelect = true
          end
          self.curIdx = idx
          if self.TBBtn then
             self.TBBtn:reloadData()
          end
          if touchCellFunc then
             touchCellFunc(data[idx])
          end

    end
    local function createFunc(index) 
          local btnCCB =  otherParam and otherParam.btnCCB 
          return FestivalActMainBtn:create(data[index+1],btnCCB)
    end

    local function refreshFunc(cell, index)   
          cell:refreshCell( data[index+1])           
    end
    local function cellSizeFunc(view, index)
         if otherParam and otherParam.btnCCB then
            local CustomUtility = Drequire("Editor.CustomUtility")
            local btnCCB = CustomUtility:LoadUi(otherParam.btnCCB)
            return btnCCB:getContentSize()
          end
          return CCSize(220,70)
    end
    local function numFunc()
        return #data
    end
    if  not self.TBBtn then
        self.TBBtn = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = otherParam and otherParam.direct or 0,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = numFunc,
            cellSizeFunc = cellSizeFunc,
            touchFunc = touchFunc
        })
        parent:addChild(self.TBBtn)  
        self.curIdx = 1
    else
        self.TBBtn:reloadData()
    end
     
end
function FestivalActBtnView:setCurIdx(idx)
    self.curIdx = idx
end
---------------------
function FestivalActMainBtn:create(info,btnCCB)
    local cell = FestivalActMainBtn.new()
    local ccbi = btnCCB or "FestivalActivitiesMainCell_v2.ccbi"
    utils.getExtendClass( "Template_ui" ):create(cell,ccbi,0,nil,true,{})
    cell:refreshCell(info)
    return cell
end

function FestivalActMainBtn:refreshCell( info ,idx)
   self.info = info
   if info.name then
      self.ui.m_activityTitle:setString(getLang(info.name))
   end
   if info.getRed then
      self.ui.m_redDotNode:setVisible(info.getRed() > 0)
      self.ui.m_redDotLabel:setString(info.getRed())
   end 
   if info.allNum then
      self.ui.m_divideLine:setVisible(idx+1 < info.allNum)
   end
   
   self.ui.m_selectSp:setVisible(info.isSelect)
   
   --倒计时
   self:removeScheduler()
   if info.endTime then
      local now = getTimeStamp()
      if now < info.endTime and not self.entry then
          
         self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
             self:onUpdateTime(dt)
          end, 1, false))
          self:onUpdateTime(0)
      end
   end
end
function FestivalActMainBtn:onUpdateTime( ... )
  -- body
    local leftTime = self.info.endTime - getTimeStamp()
    if leftTime > 0 then
      self.ui.m_activityTips:setString(CC_SECTOA(leftTime))
    else
      self.ui.m_activityTips:setString(getLang("4249604")) -- 已结束
      self:removeScheduler()
    end
end
function FestivalActMainBtn:removeScheduler()
   if self.entry then
      self:getScheduler():unscheduleScriptEntry(self.entry)
       self.entry = nil
   end
end
function FestivalActMainBtn:onEnter()
    
end

function FestivalActMainBtn:onExit()
   self:removeScheduler()
end



return FestivalActBtnView
