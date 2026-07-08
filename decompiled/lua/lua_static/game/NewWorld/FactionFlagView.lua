--联盟旗帜

local FactionFlagView = class('FactionFlagView', function()
    return PopupBaseView:create()
end)
local  ctl =  require('game.NewWorld.FactionController').getInstance()

function FactionFlagView:create(params)
    local view = FactionFlagView.new()
    Drequire("game.NewWorld.FactionFlagView_ui"):create(view,2)
    if view:initView(params) then
        return view
    end
    return view
end


function FactionFlagView:onCloseBtn( ... )
    self:call("closeSelf")
end

function FactionFlagView:initFlags(params)
    self.flags = {}
      
end 
function FactionFlagView:initView(params)
    
    self.selectId = 1

    self.condsMap = ctl:getFlagsConds()
    self.ui.m_pLabelTittle:setString(getLang("52248026"))
    self.ui.m_pLabelBtn:setString(getLang("250073"))

    self.ui.nodeBottom:setVisible(false)
    self.ui.m_pLabelDes:setVisible(false)
    
    self.kingdomInfo = params.kingdomInfo
    
    self.desBase = ""
    if self.kingdomInfo.kingdomState ~= "1" then   
          

      --  self.ui.nodeBottom:setVisible(true)

        if GlobalData:call("getPlayerInfo"):getProperty("officer") ~= KINGDOM_KING_ID then
            self.ui.m_pLabelDes:setVisible(true)
            self.desBase = "52248292"
           
        else
            self.ui.nodeBottom:setVisible(true)
        end 
    else  
        self.desBase = "52248291"
        self.ui.m_pLabelDes:setVisible(true)
    end 
    self.ui.m_pLabelDes:setString(getLang(self.desBase))
   

  
    return true
end
function FactionFlagView:onCloseButtonClick()
    
    PopupViewController:call("removePopupView", self)
end

function FactionFlagView:FactionFlagUpdate()
     
    self.flagsList = {}
    local flagsMap =  ctl:getFlagsData()
    local banners = ctl.m_frogsArr

    if not banners then 
        return 
    end 
    for  _,v in pairs(banners) do 

        local  lData  = flagsMap[v.bannerId] 

        lData.state = v.state 
        lData.isUse = v.isUse

        self.flagsList[#self.flagsList + 1]  = lData
    end 
    
    table.sort(self.flagsList,function(a,b)
        if tonumber(a.state) == tonumber(b.state) then
            if tonumber(a.isUse) == tonumber(b.isUse) then
                return tonumber(a.index) < tonumber(b.index)
            else
                return tonumber(a.isUse) > tonumber(b.isUse)
            end
        else
            return tonumber(a.state) > tonumber(b.state)
        end
    end)

--    table.sort(self.flagsList,function(a,b) 
          
--           if tonumber(a.state) > tonumber(b.state) then 

--               return true 
--           end 
          
--           if tonumber(a.index) < tonumber(b.index) then 

--             return true 
--           end 

--         return false

--     end)

     
    for  index = 1,#self.flagsList do 

        if self.flagsList[index].isUse == "1" then 
            self.selectId = index
            self.ui.m_pLabelName:setString(getLang(self.flagsList[index].name))

            self.ui.m_pControlButton12:setEnabled(self.flagsList[index].isUse ~= "1")
            break;
        end 
    end 
   
    self:updateHelpTable()

end 

function FactionFlagView:onEnter()
    
   -- gNotifierCenter:listen("FactionFlag_update", self.FactionFlagUpdate, self) --只用与打开ui时 刷新
    gNotifierCenter:listen("FactionFlag_setEnd", self.onCloseBtn, self)
    --ctl:reqKingdomAvatarData()
    self:FactionFlagUpdate()
end

function FactionFlagView:onExit()
    
   -- gNotifierCenter:ignore("FactionFlag_update", self.FactionFlagUpdate, self)
    gNotifierCenter:trigger("FactionFlag_update")
    gNotifierCenter:ignore("FactionFlag_setEnd", self.onCloseBtn, self)
end

function FactionFlagView:updateHelpTable()
	-- body

    if  not self.m_tableView  then 
        local delegate = {}
        delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
        delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
        delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
        delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
        local size = self.ui.m_Nodelist:getContentSize()
        self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
        self.m_tableView:setDelegate(delegate)
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
     
        self.ui.m_Nodelist:addChild(self.m_tableView)
    end 
    self.m_tableView:reloadData()
end


function FactionFlagView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.flagsList then return end
    
    local cell = tab:dequeueGrid()
    local itemData = self.flagsList[luaIdx]

    if not cell then 
        cell = Drequire("game.NewWorld.kingdomInfo.FactionKingdomSelectAvatarCell"):create(luaIdx) 
        local function setSelect(index)
            -- body
            if (index) == self.selectId then
                -- body
                return 
            end
            local cell =  self.m_tableView:getGrideAtIndex(self.selectId - 1)
            if cell then
                -- body
                cell:setSelect(false) 
            end
            self.selectId = index
            self:updateBySet()
        end
        cell:setSelectFun(setSelect)

    end   
    cell:refreshCell(itemData,luaIdx,self.selectId == luaIdx )
	
	return cell
end
function FactionFlagView:updateBySet()
     
    local selectInfo  = self.flagsList[self.selectId]
    
    self.ui.m_pLabelName:setString(getLang(selectInfo.name))
    

    if  selectInfo.state == "0" then  -- 未激活状态  
        
        if self.kingdomInfo.kingdomState ~= "1" then   
          
            if GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID then
                   
                self.ui.nodeBottom:setVisible(false)
                self.ui.m_pLabelDes:setVisible(true)
            end 
    
        end 
         
          local conds = string.split(selectInfo.conds,";")
          
           local condType = selectInfo.condType  
           local condTPStr = ""
           if  condType == "1" then 
                condTPStr = getLang("52248306")
           elseif condType == "2" then 
                condTPStr = getLang("52248307")
           end 
           local condStr = ""
           for  index = 1,#conds do  

              local data  = self.condsMap[conds[index]]
           
              condStr =  condStr .. getLang(data.name,data.param)
              if index  ~=  #conds then 
                condStr = condStr..condTPStr
              end 
           end
            
           local tmpStr = getLang("52248308",condStr)
           self.ui.m_pLabelDes:setString(condStr)

    else 

        if self.kingdomInfo.kingdomState ~= "1" then   
          
            if GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID then
                   
                self.ui.nodeBottom:setVisible(true)
                self.ui.m_pLabelDes:setVisible(false)
            end 
        
        end 
        self.ui.m_pLabelDes:setString(getLang(self.desBase))
    end 
    
    
    self.ui.m_pControlButton12:setEnabled(selectInfo.isUse ~= "1")
    
end

function FactionFlagView:onSureBtn()
     
    local selectInfo  = self.flagsList[self.selectId]
    
    if selectInfo.state == "1" then 
        ctl:reqChangeKingdomAvatar(selectInfo.id)
    end 
    
end

function FactionFlagView:numberOfCellsInTableView()
    return math.ceil(#self.flagsList / 4)
end

function FactionFlagView:numberOfGridsInCell()
    return 4
end

function FactionFlagView:gridSizeForTable()
    return 140, 150
end


return FactionFlagView