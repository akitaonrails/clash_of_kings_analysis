local ChangeServer2025KingdomRankView = class("ChangeServer2025KingdomRankView", PopupBaseView)
local ChangeServer2025KingdomRankCell = class("ChangeServer2025KingdomRankCell", cc.TableViewCell)

function ChangeServer2025KingdomRankView:create() 
    local view = ChangeServer2025KingdomRankView.new()
    Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025KingdomRankView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function ChangeServer2025KingdomRankView:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 208, true)
    self.m_rankData = {}
    self.pageNum = 0
    self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()
    self:initTableView()
    self.ui.m_myRankDes:setString(getLang("165844"))
    self.ui.m_textTitle1:setString(getLang("173331"))
    self.ui.m_textTitle2:setString(getLang("173332"))
    self.ui.m_textTitle3:setString(getLang("173333"))
    return true
end

function ChangeServer2025KingdomRankView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function ChangeServer2025KingdomRankView:cellSizeForTable(tab, idx)
    return 640,110
end 

function ChangeServer2025KingdomRankView:tableCellAtIndex(tab, idx)
	if idx >= #self.m_rankData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_rankData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = ChangeServer2025KingdomRankCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function ChangeServer2025KingdomRankView:numberOfCellsInTableView()
    return #self.m_rankData
end 

function ChangeServer2025KingdomRankView:refreshView()
    local rankArray = self.ctrl:getKingRankList()
    local myKingRank = self.ctrl.m_kingRankInfo.myKingRank
    self.m_rankData = rankArray

    --self.ui.m_btnFaq:setVisible(true)
    self.ui.m_lbListTip:setVisible(#self.m_rankData == 0)
    self.ui.m_myRanking:setString(myKingRank)
    self.m_tableView:reloadData()
end

function ChangeServer2025KingdomRankView:refreshRank()
    local rankInfo = self.ctrl.m_kingRankInfo
	local totalPage = tonumber(rankInfo.totalPage)
    self.rankBack = true
    if self.pageNum >= totalPage then
        self.pageNum = totalPage
    end
    local miny = self.m_tableView:minContainerOffset().y
    local pos = self.m_tableView:getContentOffset()
    self:refreshView()
    local mincurry = self.m_tableView:minContainerOffset().y
	pos.y = pos.y - miny + mincurry
	self.m_tableView:setContentOffset(pos)
    
end

function ChangeServer2025KingdomRankView:scrollViewDidScroll(view)
    if not self.rankBack then 
        return 
    end
    local mindy = self.m_tableView:minContainerOffset().y
    local dy = self.m_tableView:getContentOffset().y
    local rankInfo = self.ctrl.m_kingRankInfo
    if self.pageNum + 1 >= atoi(rankInfo.totalPage) then return end
	local dy = self.m_tableView:getContentOffset().y
    if dy > 0 then
        self.rankBack = false
        self.ctrl:reqKingRankData(self.pageNum+1)
        self.pageNum = self.pageNum + 1
    end
end

function ChangeServer2025KingdomRankView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function ChangeServer2025KingdomRankView:onClickPicBtn(pSender, event)
    local info = self.ctrl:getSelfRankInfo()
    local tag = pSender:getTag()
    if table.isNilOrEmpty(info) then return end
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("RoleInfoView"), "name")
	dict:setObject(CCString:create(info.id), "uid")
	LuaController:call("openPopViewInLua", dict)
end

function ChangeServer2025KingdomRankView:onClickBtnFaq()
	local params = {}
    params.title = getLang("53119871")
    params.info = getLang("53119872")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ChangeServer2025KingdomRankView:onEnter()
    UIComponent:call("showPopupView", 1)
    self:setTitleName(getLang("383008"))
    self.ctrl:reqKingRankData(self.pageNum)
    registerScriptObserver(self, self.refreshRank, "GET_CHANGESERVER2025_RANKKINGDATA_BACK")
end

function ChangeServer2025KingdomRankView:onExit()
    unregisterScriptObserver(self, "GET_CHANGESERVER2025_RANKKINGDATA_BACK")
end

----------------------------------------------------------------
function ChangeServer2025KingdomRankCell:create()
    local view = ChangeServer2025KingdomRankCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"ChangeServer2025KingdomRankCell.ccbi",0,nil,true,{"onClickHead"})
	if view:init() then
		return  view
	end 
	return nil 
end  

function ChangeServer2025KingdomRankCell:init()
    self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()
	return true 
end 

function ChangeServer2025KingdomRankCell:refreshCell(idx,info)
    self.m_index = idx
    self.m_info = info

    -- for i=1,3 do
    --     self.ui["m_numspr"..i]:setVisible(self.m_index == i)
    -- end

    local str = atoi(info.rank) == -1 and getLang("684622") or info.rank
    -- self.ui.m_lbRank:setVisible(self.m_index > 3)  
    -- if self.m_index > 3 then
    --     self.ui.m_lbRank:setString(str)
    -- end
    self.ui.m_lbRank:setString(str)
    self.ui.m_kingdomName:setString(info.name or "")

    local kingName = ""
    if info.kingName == "" then
        kingName = getLang("110025", getLang("110077"))
    else
        kingName = getLang("110025", info.kingName)
    end
    self.ui.m_kingName:setString(kingName)

    self.ui.m_lbScore:setString(CC_CMDITOAL(atoi(info.score)))

    local banner = info.banner
    if string.isNilOrEmpty(banner) then
        banner = "UN.png"
    else
        banner = banner .. ".png"
    end
    if not GlobalData:call("shared"):call("checkModelAllow","showAllFlags") then 
        banner = "COK.png"
    end
    local spr = CCLoadSprite:call("createSprite", banner)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)
    self.ui.m_nodeIcon:removeAllChildren()
    self.ui.m_nodeIcon:addChild(spr)
end 

function ChangeServer2025KingdomRankCell:onClickHead()
    -- if not self.m_info then return end
	-- local dict = CCDictionary:create()
	-- dict:setObject(CCString:create("RoleInfoView"), "name")
	-- dict:setObject(CCString:create(self.m_info.uid), "uid")
	-- LuaController:call("openPopViewInLua", dict)
end
----------------------------------------------------------------

return ChangeServer2025KingdomRankView