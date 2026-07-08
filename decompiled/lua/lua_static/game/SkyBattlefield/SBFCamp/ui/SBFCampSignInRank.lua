
local SignInRankCell = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
SignInRankCell.__index = SignInRankCell
local SBFCampSignInRank = class("SBFCampSignInRank", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function SBFCampSignInRank:ctor(params)
    --local viewSize = params.viewSize
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
    utils.getExtendClass( "Template_ui" ):create(self,"SBFSignInRank.ccbi",0,nil,true,{
		'onClickClose','onReturnButtonClick'
	})
	self:initView()
end

function SBFCampSignInRank:initView()
    self.m_rankArr = {}
    self:initTableView()
    self.m_campCtrl = SBFCampCtrl.getInstance()
	--self.m_campCtrl:reqAngelCampSigUpRank()
	self.ui.m_rankLab:setString(getLang("623009"))
	self.ui.m_nameLab:setString(getLang("115825"))
	self.ui.m_powerLab:setString(getLang("52661144"))
	
	self.ui.m_des:setString(getLang("52661400"))
	self:refreshView()
	return true
end

function SBFCampSignInRank:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTitleName("报名排行")
    registerScriptObserver(self, self.refreshView, "ANGEL_CAMP_INFO_BACK")
end

function SBFCampSignInRank:onExit()
    --gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "ANGEL_CAMP_INFO_BACK")
end


function SBFCampSignInRank:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
-- refreshView -- 刷新视图
function SBFCampSignInRank:refreshView()
    self.m_data = self.m_campCtrl.m_signRankData
	if self.m_data then
		self.ui.m_ranDes:setString(getLang("52661044",self.m_data.topNum))
	end
	
	self.m_rankArr = self.m_campCtrl.m_signRankData.rank
	if table.isNilOrEmpty(self.m_rankArr) then 
		return
	end
	local myRank = tonumber(self.m_data.myRank) < 0 and getLang("150290") or getLang("150310",self.m_data.myRank)
	
	self.ui.m_rank:setString(myRank)
    self.m_tableView:reloadData()
	self.ui.m_power:setString(getLang("52661143")..":"..CC_CMDITOA(SBFCampCtrl.getInstance().m_matchPower))
	-- 没有报名 不是自己阵营的 不显示
	if self.m_campCtrl.m_cId < -1 or self.m_campCtrl.m_cId ~= tonumber(self.m_data.campId) then
		self.ui.m_rank:setString("")
	end
end

-- initTableView -- 初始化tableview
function SBFCampSignInRank:initTableView()
    self.ui.m_listView:removeAllChildren()
	self.ui.m_listView:setContentSize(cc.size(self.ui.m_listView:getContentSize().width,self.ui.m_listView:getPositionY() - 105))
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

function SBFCampSignInRank:cellSizeForTable(table, idx)
	if (idx >= #self.m_rankArr) then return 0, 0 end	
	return 640, 105	
end

function SBFCampSignInRank:tableCellAtIndex(table, idx)
	if (idx >= #self.m_rankArr) then return end
	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then 
			node:refreshCell(self.m_rankArr[idx+1],idx)
		end
	else
		cell = cc.TableViewCell:create()
		local node = SignInRankCell:create()
        if node then
            node:refreshCell(self.m_rankArr[idx+1],idx)
            node:setTag(666)
		    cell:addChild(node)
        end
	end
	return cell
end

function SBFCampSignInRank:numberOfCellsInTableView(table)
	return #self.m_rankArr  or 0
end

function SBFCampSignInRank:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end
------------------------SignInRankCell-----------------------------
function SignInRankCell:create()
	local node = SignInRankCell.new()
	if (node:initNode()) then
		return node
	end
end
function SignInRankCell:initNode()
	local ccbUri = "SBFSignInRankCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
   
    return true
end

function SignInRankCell:refreshCell(data, idx)
   --self.ui.m_head:setSpriteFrame()
   self.m_rank:setString(data.rank)
   self.m_name:setString(data.name)
   self.m_power:setString(CC_CMDITOA(data.score))
   --self.ui.m_num:setString(data.num)
end

return SBFCampSignInRank