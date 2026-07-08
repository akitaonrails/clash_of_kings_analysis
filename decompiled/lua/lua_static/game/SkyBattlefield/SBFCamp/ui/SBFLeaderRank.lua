
local RankCell = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
RankCell.__index = RankCell

local SBFLeaderRank = class("SBFLeaderRank", function ( )
    return PopupBaseView:create()
end)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")


-- function SBFLeaderRank:ctor(params)
--     --local viewSize = params.viewSize
--     utils.getExtendClass( "Template_ui" ):create(self,"SBFLeaderRankView.ccbi",0,nil,true,{
-- 		'onClickClose','onReturnButtonClick'
-- 	})
-- 	self:initView()
-- end
function SBFLeaderRank:create()
    CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
	local view = SBFLeaderRank.new()
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFLeaderRankView_ui"):create(view, 0)
    if view:initView() then
       return view
    end
end
function SBFLeaderRank:initView()
    self.m_data = {}
    self:initTableView()
    self.m_campCtrl = SBFCampCtrl.getInstance()
	self.ui.m_numLab:setString(getLang("52661238"))
	self.ui.m_nameLab:setString(getLang("165222"))
	self.ui.m_powerLab:setString(getLang("52661144"))
	self.ui.m_ranDes:setString(getLang("52661058",3))
	self:refreshView()
	return true
end

function SBFLeaderRank:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTitleName(getLang("52661057"))
    registerScriptObserver(self, self.refreshView, "ANGEL_CAMP_INFO_BACK")
end

function SBFLeaderRank:onExit()
    --gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "ANGEL_CAMP_INFO_BACK")
end

function SBFLeaderRank:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
-- refreshView -- 刷新视图
function SBFLeaderRank:refreshView()
    self.m_data = self.m_campCtrl.m_leaderRank
    self.m_tableView:reloadData()
end

-- initTableView -- 初始化tableview
function SBFLeaderRank:initTableView()
    self.ui.m_listView:removeAllChildren()
    self.ui.m_listView:setContentSize(cc.size(self.ui.m_listView:getContentSize().width,self.ui.m_listView:getPositionY()))
    self.viewSize = self.ui.m_listView:getContentSize()
    self.m_tableView = cc.TableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listView:addChild(self.m_tableView)

end

function SBFLeaderRank:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end	
	return 640, 110		
end

function SBFLeaderRank:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end
	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then 
			node:refreshCell(self.m_data[idx+1],idx)
		end
	else
		cell = cc.TableViewCell:create()
		local node = RankCell:create()
        if node then
            node:refreshCell(self.m_data[idx+1],idx)
            node:setTag(666)
		    cell:addChild(node)
        end
	end
	return cell
end

function SBFLeaderRank:numberOfCellsInTableView(table)
	return #self.m_data  or 0
end

function SBFLeaderRank:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end
------------------------RankCell-----------------------------
function RankCell:create()
	local node = RankCell.new()
	if (node:initNode()) then
		return node
	end
end
function RankCell:initNode()
	local ccbUri = "SBFLeaderRankCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
   
    return true
end

function RankCell:refreshCell(data, idx)
	self.m_name:setString(data.name)
	self.m_power:setString(CC_CMDITOA(data.power))
	self.m_num:setString(data.vote)
	local rank = tonumber(data.rank)
	--self.m_head:setSpriteFrame(CCLoadSprite:call("loadResource", data.uinfo.pic))
	
	local head = CCCommonUtilsForLua:call("makeUserHeadIcon",data.uinfo.uid, data.uinfo.pic, data.uinfo.picfraId, data.uinfo.picVer, 55)
    self.m_headNode:addChild(head)
    self.m_rankSp:setVisible(false)
    self.m_numText:setVisible(false)
    -- self.m_numspr1:setVisible(false)
    -- self.m_numspr2:setVisible(false)
    -- self.m_numspr3:setVisible(false)
    self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "tiankongzhanchang70.png"))
    if rank < 4 then
        self.m_rankSp:setVisible(true)
        self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "tiankongzhanchang7"..(rank)..".png"))
        self.m_rankSp:setSpriteFrame(CCLoadSprite:call("loadResource", "Alliance_Ranking"..(rank+1)..".png"))
    else
        self.m_numText:setVisible(true)    
        self.m_numText:setString(CC_ITOA(rank))
    end
    self.m_bg:setContentSize(cc.size(640,100))
    local gd = GlobalData:call("shared")
    if (data.uid==gd:getProperty("playerInfo"):getProperty("uid")) then
        --self.m_selfheadSpr:setVisible(true)
        --self.m_otherheadSpr:setVisible(false)
        --self.m_sprBG4:setVisible(true)
        --self.m_sprBG1:setVisible(false)
        --self.m_sprBG2:setVisible(false)
        --self.m_sprBG3:setVisible(false)
    else
        --self.m_selfheadSpr:setVisible(false)
        --self.m_otherheadSpr:setVisible(true)
        --self.m_sprBG4:setVisible(false)
    end

    -- if (string.len(info_alliancename) ~= 0) then
    --     allname =_lang_1("108596", info_alliancename)
    --     name = "(" .. info_abbr .. ")" .. info_name
    -- elseif (string.len(info_abbr) ~= 0) then
    --     allname = ""
    --     name = "(" .. info_abbr .. ")" .. info_name
    -- else
    --     allname = ""
    --     name = info_name
    -- end
 
end

return SBFLeaderRank