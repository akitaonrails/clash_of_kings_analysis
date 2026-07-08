-- 天空之境-登岛确认
local TheHeavensExploreComfirmView = class("TheHeavensExploreComfirmView",
	function()
		return PopupBaseView:create()
	end
)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function TheHeavensExploreComfirmView:create(exploreNum,landId,hardLevel,hardLevelName)
	local view = TheHeavensExploreComfirmView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TheHeavensExploreComfirmView.ccbi",0,nil,true,{"onClickExploreBtn","onCloseButtonClick"})
	if view:initView(exploreNum,landId,hardLevel,hardLevelName) then
		return view
	end
end

function TheHeavensExploreComfirmView:initView(exploreNum,landId,hardLevel,hardLevelName)
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.exploreNum = exploreNum
	self.landId = landId
	self.exploreRewardData = self.thCtrl:getExploreRewards(self.landId)
	local showExploreNeed = not table.isNilOrEmpty(self.exploreRewardData)
	self.showExploreNeed = showExploreNeed
	self.hardLevel = hardLevel
	self.hardLevelName = hardLevelName

	self.ui.m_titleLabel:setString(getLang("52645208"))
	self.ui.m_lbBtn:setString(getLang("106228"))
	self.ui.m_lbTitle2:setString(getLang("52645209"))
	

	local touchSize = showExploreNeed and cc.size(580,520) or cc.size(580,340)
	self.ui.m_touchNode:setContentSize(touchSize)
	local lbTitlePosY = showExploreNeed and 245 or 160
	self.ui.m_bg1:setContentSize(not showExploreNeed)
	self.ui.m_bg2:setVisible(showExploreNeed)
	self.ui.m_titleLabel:setPositionY(lbTitlePosY)
	self.ui.m_closeButton:setPositionY(lbTitlePosY)
	self.ui.m_desc:setPositionY(showExploreNeed and 190 or 110)
	self.ui.m_btnNode:setPositionY(showExploreNeed and -185 or -100)

	self.ui.m_exploreNeedNode:setVisible(showExploreNeed)
	if self.m_exploreTableView then
		self.m_exploreTableView:reloadData()
	else
		self:createExploreTableView()
	end
	self:setLogDesc()

	registerTouchHandler(self)
	return true
end

function TheHeavensExploreComfirmView:setLogDesc()
	local text = self:getLogDesc()
	self.ui.m_infoList:removeAllChildren()
	local width = self.ui.m_infoList:getContentSize().width
	local ContentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
    ContentLabel:setAnchorPoint(cc.p(0, 0))

	local scrollView = cc.ScrollView:create()
	if scrollView ~= nil then
		scrollView:setViewSize(self.ui.m_infoList:getContentSize())
		scrollView:setPosition(cc.p(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.ui.m_infoList:addChild(scrollView);
		local mainNode = cc.Node:create()
		scrollView:addChild(mainNode)
		mainNode:addChild(ContentLabel)
		mainNode:setPosition(cc.p(0, 0))
		local contentSize = ContentLabel:getContentSize()
		scrollView:setContentSize(contentSize)
		scrollView:setContentOffset(CCPoint(0, self.ui.m_infoList:getContentSize().height - contentSize.height))
		local viewSize = scrollView:getViewSize()
		scrollView:setTouchEnabled(contentSize.height > viewSize.height)
	end

	return ContentLabel
end

function TheHeavensExploreComfirmView:getLogDesc()
	local landCfg = self.thCtrl:getLandCfgById(self.landId)
	if not landCfg then return end
	local landName = getLang(landCfg.name)
	local text = ""
	if self.showExploreNeed then
		if self.hardLevel>4 then
			text = getLang("52645207",landName, self.hardLevelName)
		else
			text = getLang("52645206",landName)
		end
	else
		text = getLang("52645205", self.hardLevelName)
	end
	return text
end

---------------------------- 探索-奖励预览单元 start----------------------------
local TheHeavensRewardCellSuper = Drequire("game.TheHeavens.TheHeavensRewardCell")
local TheHeavensRewardCell = class('TheHeavensRewardCellV2', TheHeavensRewardCellSuper)
function TheHeavensRewardCell:create(data, idx, iconSize, parentView)
    local ret = TheHeavensRewardCell.new()
	Drequire("game.TheHeavens.TheHeavensRewardCell_ui"):create(ret)
	if ret:initView(data, idx, iconSize, parentView) then
		return ret
    end
    return nil
end

function TheHeavensRewardCell:setData(info, idx, iconSize)
	TheHeavensRewardCellSuper.setData(self, info, idx, iconSize)
	self.ui.m_lockSpr:setVisible(self.ui.m_lblName:isVisible())
end

function TheHeavensRewardCell:initView(data, idx, iconSize, parentView)
	TheHeavensRewardCellSuper.initView(self, data, idx, iconSize, parentView)
	self.ui.m_lblName:setContentSize(cc.size(60, 20))
	return true
end
---------------------------- 探索-奖励预览单元 end----------------------------
local gridRowNum = 4
function TheHeavensExploreComfirmView:gridAtIndex(tab, idx)
	if (idx >= #self.exploreRewardData) then return end
	local cell = tab:dequeueGrid()
	local data = self.exploreRewardData[idx + 1]
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(data, idx, 65) end
	else
	 	local node = TheHeavensRewardCell:create(data, idx, 65)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end
-- 探索所需
function TheHeavensExploreComfirmView:createExploreTableView()
	self.ui.m_nodeList:removeAllChildren()
	if not self.m_exploreTableView then
		local listSize = self.ui.m_nodeList:getContentSize()
		local delegate = {
			gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end,
			numberOfCellsInTableView = function(tab) return #self.exploreRewardData end,
			numberOfGridsInCell = function (tab) return 1 end,
			gridSizeForTable = function(tab, idx) return 85, 85 end
		}
		self.m_exploreTableView = require("game.utility.TableViewMultiCol").new(listSize)
		self.m_exploreTableView:setDelegate(delegate)
		self.m_exploreTableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
		self.ui.m_nodeList:addChild(self.m_exploreTableView)
	end
	self.m_exploreTableView:reloadData()
end

function TheHeavensExploreComfirmView:onClickExploreBtn()
	self.thCtrl:requestStartExpore({num=self.exploreNum})
	self:call("closeSelf")
end

function TheHeavensExploreComfirmView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensExploreComfirmView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TheHeavensExploreComfirmView:onCloseButtonClick()
	self:call("closeSelf")
end

return TheHeavensExploreComfirmView