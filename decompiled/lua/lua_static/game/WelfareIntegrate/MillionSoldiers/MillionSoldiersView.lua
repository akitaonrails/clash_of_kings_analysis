--日常  百万雄兵界面

local MillionSoldiersView = class("MillionSoldiersView", function()
    return cc.Layer:create()
end)
function MillionSoldiersView:ctor(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName","millionSoldiers_face")
    Drequire("game.WelfareIntegrate.MillionSoldiers.MillionSoldiersView_ui"):create(self,0,viewSize)
    self.ctl = require("game.WelfareIntegrate.MillionSoldiers.MillionSoldiersController"):getInstance()
    self.actId = self.ctl.actId
	
end

function MillionSoldiersView:create(viewSize)
    local view = MillionSoldiersView.new(viewSize)
   
    if view:initView() then
        return view
    end
    return false
end

function MillionSoldiersView:initView()
    local tv = tolua.cast(self.ui.m_listTableView, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_FOR_INDEX)
    tv:registerScriptHandler(function(tab, idx) 
        return self:tableCellAtIndex(view, idx) end, 
        cc.TABLECELL_SIZE_AT_INDEX)  
    tv:registerScriptHandler(function(tab, idx) 
        return self:tblCellSizeForTable(view, idx) end, 
        cc.TABLECELL_SIZE_FOR_INDEX)  
    self.ctl:reqData(self.actId)
    self.curTag = 1
    return true
end

function MillionSoldiersView:tblCellSizeForTable(tab, idx)
    local index = idx + 1
    
    local task = self.ctl.tasks[self.curTag][index]
    local raw = 1
    local rwd = GlobalData:call("getCachedRewardData", task.rewardId)
    if rwd then
        rwd = arrayToLuaTable(rwd)  
        local tempL = task.type == 1 and #rwd - 1 or  #rwd
        local len = next(rwd) == nil and 1 or tempL 
        
        raw = math.ceil((len )/4 )
    end

    local width, height = 640, 60 + raw* 94
    
    return width,height
end

function MillionSoldiersView:tableCellAtIndex(tab, idx)
    local index = idx + 1
    local task = self.ctl.tasks[self.curTag][index]
    local width,height = self:tblCellSizeForTable(tab, idx)
    local cellClass = Drequire("game.WelfareIntegrate.MillionSoldiers.MillionSoldiersCell")
    local cell = cellClass:create(cc.size(width,height),self.ctl)
    cell:refreshCell(task, idx)
    return cell
end

function MillionSoldiersView:refreshUI()
    -- --刷新按钮
    for index = 1, 2 do
       self.ui["m_btn"..index]:setEnabled(index ~= self.curTag)
    end
    local des = {"52034106","52034107"}
    self.ui.m_lbDesc:setString(getLang(des[self.curTag]))
  
   self:getRewardBack()
end
function MillionSoldiersView:getRewardBack()
    local list = {}
     for i, v in ipairs(self.ctl.tasks[self.curTag]) do
          local rewardId = v.rewardId
          local rwd = GlobalData:call("getCachedRewardData", rewardId)
          if rewardId ~= "" and not rwd then
            table.insert(list,rewardId)
          end
     end
     if next(list) ~= nil then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
     else
        self.ui:setTableViewDataSource("m_listTableView",self.ctl.tasks[self.curTag])
     end
    
end

function MillionSoldiersView:onClickBtn(pSender,type)
    local tag = pSender:getTag()
    if tag > 2 or tag < 1 then return end
    if self.curTag == tag then return end
    self.curTag = tag
    self:refreshUI()
end

function MillionSoldiersView:payFinished()
    self.ctl:reqData(self.actId)
end
function MillionSoldiersView:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "millionSoldiers_refresh")
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function MillionSoldiersView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "millionSoldiers_refresh")
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
return MillionSoldiersView

