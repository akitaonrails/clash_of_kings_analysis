--阵营战争详情
local R = tostring


local SkyCampWarRootView = class("SkyCampWarRootView", function()
    return PopupBaseView:create()
end)

local ccud = cc.UserDefault:getInstance()

function SkyCampWarRootView:create(cityIndex)
    local view = SkyCampWarRootView.new()
    Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampWarView_ui"):create(view, 0)
    if view:initView(cityIndex) == false then
        return nil
    end
    return view
end

function SkyCampWarRootView:initView(cityIndex)
     
    self.warCtl =  require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
    self.m_warInfo = {} --总数据
    self.m_viewWarInfo = {} --当前显示的列表
    self.m_tabType = 1

    CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_bottomNode, NODEPOS_X.BOTTOM)
    -- CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_infoList, NODEPOS_X.CENTER)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn1, getLang("600114"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn2, getLang("682480"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn3, getLang("682472"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn4, getLang("133103"))

    self.ui.m_btnTroop:setVisible(false)

    return true
end




function SkyCampWarRootView:rushWarView() --根据复选框刷新数据
    self.m_viewWarInfo = self:getViewList(tostring(self.m_tabType))
    self:initWarTableView()
    
end 

function SkyCampWarRootView:refreshSubTab() --根据复选框刷新数据
    
    self.ui.m_tabBtn1:setEnabled(self.m_tabType ~= 1)
    self.ui.m_tabBtn2:setEnabled(self.m_tabType ~= 2)
    self.ui.m_tabBtn3:setEnabled(self.m_tabType ~= 3)
    self.ui.m_tabBtn4:setEnabled(self.m_tabType ~= 4)
    self.ui.m_infoTxt:setVisible(self.m_tabType == 1)
    
   self:rushWarView()

end 

function SkyCampWarRootView:onClickTab1()
    self.m_tabType  =  1
    self:refreshSubTab()
end  

function SkyCampWarRootView:onClickTab2()
    self.m_tabType  =  2
    self:refreshSubTab()
end  
function SkyCampWarRootView:onClickTab3()
    self.m_tabType  =  3
    self:refreshSubTab()
end  
function SkyCampWarRootView:onClickTab4()
    self.m_tabType  =  4
    self:refreshSubTab()

end  
function SkyCampWarRootView:getBattleType(data)

    local battleType =  -1 
    if data.teamId  == "" then 
        if data.mySide == "1" then 
           battleType = 0
        else
           battleType = 1
        end 
    else 
        if data.mySide == "1" then 
           battleType = 2
        else
           battleType = 3
        end 
    end 

    if data.monsterCount then 
         if tonumber(data.monsterCount) <= 1 then 
           battleType = 1
         else 
           battleType = 3
         end 
    end 

    return battleType
end 

function SkyCampWarRootView:updateWarInfo(tbl) --更新数据
  Dprint("updateWarInfo")
  self.m_warInfo = {}
  self.m_viewWarInfo = {}
   for  k,v in pairs(tbl.list or {}) do 

        v.m_battle = self:getBattleType(v)
        v.isboss  =(v.targetType == R(WorldCityType.ActBossTile))
        v.view_type = 1
        
        local tabKey = "1"
        if v.isboss then 
            tabKey = "4"
        else 
            if  v.m_battle  == 2 then  --组队进攻
                tabKey = "2"
            elseif v.m_battle  == 3 then --组队防守 
                tabKey = "3"
            end 
        end 
        if not  self.m_warInfo[tabKey] then 
            self.m_warInfo[tabKey] = {}
        end  
        self.m_warInfo[tabKey][#self.m_warInfo[tabKey] + 1] = v
      
       if  not self.m_warInfo["1"]  then 
            self.m_warInfo["1"] = {}
       end 
       self.m_warInfo["1"][ #self.m_warInfo["1"] + 1] = v
   end

   for  k,v in pairs(tbl.list2 or {}) do 

    v.m_battle = self:getBattleType(v)
    v.isboss  =(v.targetType == R(WorldCityType.ActBossTile))
    v.view_type = 1
    local tabKey = "1"
    if v.isboss then 
        tabKey = "4"
    else 
        if  v.m_battle  == 2 then  --组队进攻
            tabKey = "2"
        elseif v.m_battle  == 3 then --组队防守 
            tabKey = "3"
        end 
    end 
   
    if not  self.m_warInfo[tabKey] then 
        self.m_warInfo[tabKey] = {}
    end  
    self.m_warInfo[tabKey][#self.m_warInfo[tabKey] + 1] = v


   if  not self.m_warInfo["1"]  then 
        self.m_warInfo["1"] = {}
   end 
    self.m_warInfo["1"][ #self.m_warInfo["1"] + 1] = v
   end

   self:onClickTab1()
end 

function SkyCampWarRootView:getViewList(index) --根据复选框刷新数据
   

   return  self.m_warInfo[index] or {}
end 

function SkyCampWarRootView:onEnter()
    self:setTitleName(getLang("80000263"))
    gNotifierCenter:listen("update_skyCampWar_info", self.updateWarInfo, self)
    self.warCtl:reqSkyCampWar()
end

function SkyCampWarRootView:onExit()
    gNotifierCenter:ignore("update_skyCampWar_info", self.updateWarInfo, self)
	self:stopAllActions()
end


function SkyCampWarRootView:initWarTableView()
     
    local height = self.ui.m_bottomNode:getPositionY()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_infoList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function SkyCampWarRootView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.m_viewWarInfo) then return end
    
    local luaIndex  = idx +1 
	local warInfo  =  self.m_viewWarInfo[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampWarCell"):create() --默认为0
	end
	cell:updateView(warInfo)
	return cell
end

function SkyCampWarRootView:numberOfCellsInTableView(tabView)
   
	return #self.m_viewWarInfo
end


function SkyCampWarRootView:cellSizeForTable(tabView, idx)
	return 640, 360
end



return SkyCampWarRootView