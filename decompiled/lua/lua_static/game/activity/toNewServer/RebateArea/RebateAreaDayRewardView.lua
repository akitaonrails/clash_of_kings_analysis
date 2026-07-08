---新服助力 每日领奖
local RebateAreaDayRewardView = class("RebateAreaDayRewardView", cc.Layer)
local RebateAreaDayRewardCell = class("RebateAreaDayRewardCell", function()
    return CCTableViewCell:new() 
end)


function RebateAreaDayRewardView:ctor(createView,ctl) 

	CCLoadSprite:call("loadDynamicResourceByName", "king_return_face1")
	Drequire("game.activity.toNewServer.RebateArea.RebateAreaDayRewardView_ui"):create(self, 0,createView)	
    self.ctl =  ctl
end

function RebateAreaDayRewardView:create(createView,ctl)
    local node = RebateAreaDayRewardView.new(createView,ctl)
	if node:initNode() then return node end
end

function RebateAreaDayRewardView:initNode( )	
	  local tv = tolua.cast(self.ui.m_listTableView, "cc.TableView")
      tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
      tv:unregisterScriptHandler(cc.TABLECELL_SIZE_FOR_INDEX)
      tv:registerScriptHandler(function(tab, idx) 
          return self:tableCellAtIndex(view, idx) end, 
          cc.TABLECELL_SIZE_AT_INDEX)  
      tv:registerScriptHandler(function(tab, idx) 
          return self:tblCellSizeForTable(view, idx) end, 
          cc.TABLECELL_SIZE_FOR_INDEX)  
    
    self:getRewardBack()
   
	return true
end



function RebateAreaDayRewardView:tblCellSizeForTable(tab, idx)
    local index = idx + 1
    
    local task = self.ctl.dayData[index]
    local raw = 1
    local rwd = GlobalData:call("getCachedRewardData", task.rewardId)
    if rwd then
        rwd = arrayToLuaTable(rwd)  
        local len = next(rwd) == nil and 1 or #rwd 
        raw = math.ceil((len )/4 )
    end

    local width, height = 640, 60 + raw* 94
    
    return width,height
end

function RebateAreaDayRewardView:tableCellAtIndex(tab, idx)
    local index = idx + 1
    local task = self.ctl.dayData[index]
    local width,height = self:tblCellSizeForTable(tab, idx)
   
    local cell = RebateAreaDayRewardCell:create(cc.size(width,height),self.ctl)
    cell:refreshCell(task, idx)
    return cell
end
function RebateAreaDayRewardView:getRewardBack()
    local list = {}
     for i, v in ipairs(self.ctl.dayData) do
          local rewardId = v.rewardId
          local rwd = GlobalData:call("getCachedRewardData", rewardId)
          if rewardId ~= "" and not rwd then
            table.insert(list,rewardId)
          end
     end
     if next(list) ~= nil then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
     else
        self.ui:setTableViewDataSource("m_listTableView",self.ctl.dayData)
     end
    
end

function RebateAreaDayRewardView:refreshUI( )

    self.ui:setTableViewDataSource("m_listTableView",self.ctl.dayData)
  

end


function RebateAreaDayRewardView:onEnter( )
	
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.refreshUI, "RebateAreaDayRewardView_refresh")
   
   
end

function RebateAreaDayRewardView:onExit( )
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
	unregisterScriptObserver(self, "RebateAreaDayRewardView_refresh")
	
end

function RebateAreaDayRewardCell:create(size)
    local view = RebateAreaDayRewardCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"RebateAreaDayRewardCell.ccbi",0,size,true,{"onBuyButtonClick"})
    
    return view
end

function RebateAreaDayRewardCell:createItem(rwdData,parent)
    if next(rwdData) == nil then return end
    local LINE = 4
    for index, value in ipairs(rwdData) do
        -- body
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        item:refreshCell(value)
        item:setAnchorPoint(ccp(0, 0.5))
        item:setScale(1.2)
        parent:addChild(item)
        local size = item:getContentSize() 
        local x = (index - 1) % LINE * size.width 
        local y = 0 - math.floor((index - 1) / LINE) * size.height 
        item:setPosition(cc.p(x,y))
    end
    
end
function RebateAreaDayRewardCell:refreshCell(info,idx)
    self.info = info
    self.ui.m_nodeSpecial:setVisible(false)
    local rwd = GlobalData:call("getCachedRewardData", info.rewardId)
    local rwdData = arrayToLuaTable(rwd)  
    self.ui.m_ItemNode:removeAllChildren() 
    self:createItem(rwdData, self.ui.m_ItemNode)
    self.ui.m_buyButton:setEnabled(not info.isReward)

    local text = info.isReward and "101312" or "101313"
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, getLang(text))
    self.ui.m_lbDesc:setString(info.desc)
end
function RebateAreaDayRewardCell:onBuyButtonClick( ... )
    -- body
    self.ui.m_buyButton:setEnabled(false)
    if self.info.reqGetReward then
        self.info.reqGetReward()
    end
end


return RebateAreaDayRewardView