

---------------------------消息逻辑 ---------------------------
local DragonTowerRankListDataCmd = class("DragonTowerRankListDataCmd", LuaCommandBase)
function DragonTowerRankListDataCmd.create()
    local ret = DragonTowerRankListDataCmd.new()--getLv int 要领取的档位
    ret:initWithName("dragontower.ranking")   
    return ret
end

function DragonTowerRankListDataCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("DragonTowerRankListDataCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("DragonTowerRankListDataCmd_get_data",params)

  
    return true
end
--------------------------- 消息逻辑 End ---------------------------

---------------------------界面逻辑 ---------------------------


local DragonTowerRankList = class("DragonTowerRankList",
	function()
        return PopupBaseView:create()
    end
)
DragonTowerRankList.__index = DragonTowerRankList




local DragonTowerRankCell = Drequire("game.rank.PlayerRankListCell")

local CELL_WIDTH = 600
local CELL_HEIGHT = 70
local CELL_HEIGHT_FIRST = 500
local CELL_HEIGHT_LAYER = 250


-- DragonTowerRankList.m_tableView = nil

function DragonTowerRankList:create()
	dump("DragonTowerRankList-----")
    local view = DragonTowerRankList.new()
    Drequire("game.dragonTower.DragonTowerRankList_lua_ui"):create(view, 0)
    if view:initView() then
        return view
    else
    	return nil
    end
end



function DragonTowerRankList:initView()

  
   
    self.m_myWeekRank = 0
    self.m_myHistoryRank = 0
    
	self:setIsHDPanel(true)	

	CCLoadSprite:call("doResourceByCommonIndex", 518, true)

	local addHeight = self:getExtendHeight()
	local bgBatch =  CCCommonUtilsForLua:call("makeBatchBG", self, cc.Director:getInstance():getIFWinSize(), ccp(0, 1), 1)	
    bgBatch:setPositionY(-addHeight)

    local oldWidth = self.ui.m_listNode:getContentSize().width
    local oldHeight =self.ui.m_listNode:getContentSize().height
   

    self.ui.m_rankText:setString(getLang("138013",getLang("169098")))
    self.ui.m_nameTitle:setString(getLang("115825"))
    self.ui.m_layerTitle:setString(getLang("169068"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_weekBtn, getLang("115300"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_historyBtn, getLang("115813"))

    self.curTab = 1

     self.ui.m_weekBtn:setEnabled(false)
     self.ui.m_historyBtn:setEnabled(true)   

    --请求数据
    local cmd = DragonTowerRankListDataCmd.create()
	cmd:send()	


    return true
end

function DragonTowerRankList:showTableview(data)

   dump(data,' self.showTableview------Data')

    local rankCell = Drequire("game.dragonTower.DragonTowerRankListCell")

    if self.m_tableView then
        self.m_tableView:reloadData()
    else
        local listViewSize = self.ui.m_listNode:getContentSize()

        local function _touchFunc(cell)
            cell:touchFunc()

        end

	    local function createFunc(index)          
	        return rankCell:create(data[index+1])
	    end

	    local function refreshFunc(cell, index)	    	
	    	cell:setData(data[index+1])           
	    end

	    local function cellSizeFunc(view, index)
	    	  return cc.size(625, 120)
	    end

	    local function _numFunc()
	    	
	        return #data
	    end

	    self.m_tableView = require("game.utility.TableViewExt").new({
	            size        = self.ui.m_listNode:getContentSize(),
	            direction   = kCCScrollViewDirectionVertical,
	            createFunc  = createFunc,
	            refreshFunc = refreshFunc,
	            numFunc     = _numFunc,
	            cellSizeFunc = cellSizeFunc,
	            touchFunc = _touchFunc
	        })
	     self.ui.m_listNode:addChild(self.m_tableView)       
   end
end

function DragonTowerRankList:onWeekBtnClick()
	
    self.curTab = 1
    self.ui.m_listNode:removeAllChildren();
    self.m_tableView = nil
    self:refreshUI(self.m_data)	

end

function DragonTowerRankList:onHistoryBtnClick()

   self.curTab = 2
   self.ui.m_listNode:removeAllChildren();
   self.m_tableView = nil
   self:refreshUI(self.m_data) 

end

function DragonTowerRankList:onTipBtnClick()  

  local view = TipsView:call("create", _lang("108106"), 0)
    PopupViewController:addPopupView(view)  

end

function DragonTowerRankList:refreshUI(data)

  --数据解析
    if(not data) then
    	return 
    end
    self.m_historyRankData = data["historyranking"]
    self.m_weekRankData =  data["weeklyranking"]
   


    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
 
        if self.m_weekRankData then
            for k,v in pairs(self.m_weekRankData) do
                 if v.uid == myUid then
                    self.m_myWeekRank = tonumber(v.rank)	
                    break
                 end
            end          
        end


        if self.m_historyRankData then
            for k,v in pairs(self.m_historyRankData) do
                 if v.uid == myUid then
                    self.m_myHistoryRank = tonumber(v.rank)
                    break
                 end
            end          
        end  

   local data = nil
   local isWeekEnable = false
   local isHistoryEnable = false
   local myRank = 0
   if self.curTab == 1 then
      data = self.m_weekRankData
      isHistoryEnable = true
      myRank = self.m_myWeekRank
   elseif self.curTab == 2 then
   	  data = self.m_historyRankData
   	  isWeekEnable = true
   	  myRank = self.m_myHistoryRank
   end  

   self.ui.m_weekBtn:setEnabled(isWeekEnable)
   self.ui.m_historyBtn:setEnabled(isHistoryEnable)

     --我的排名
    if(myRank <= 150 and myRank > 0) then    
        self.ui.m_rankText:setString(getLang("138013", myRank))
    else
        self.ui.m_rankText:setString(getLang("138013", getLang("169098")))
    end
  
   self:showTableview(data)

end


function DragonTowerRankList:onEnter()

	self:setTitleName(getLang("169067"))
    -- local t = tolua.cast(self, "cc.Node")

    local function refresh( ref )
        local tbl = dictToLuaTable(ref)      
          
           self.m_data = tbl
           self:refreshUI(tbl)
     end
    	
    local handler = self:registerHandler(refresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "DragonTowerRankListDataCmd_get_data")
    --registerScriptObserver(self, self.testRefresh, "DragonTowerRankListDataCmd_get_data")
end

function DragonTowerRankList:onExit()
	 CCSafeNotificationCenter:unregisterScriptObserver(self, "DragonTowerRankListDataCmd_get_data")
end

function DragonTowerRankList:testRefresh(ref)
end


return DragonTowerRankList







