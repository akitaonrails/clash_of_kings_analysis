-- 天空之境-日志cell
local TheHeavensFightLogCell = class("TheHeavensFightLogCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensFightLogCell.__index = TheHeavensFightLogCell

function TheHeavensFightLogCell:create()
    local ret = TheHeavensFightLogCell.new()
	utils.getExtendClass( "Template_ui" ):create(ret,"TheHeavensFightLogCell.ccbi",0,nil,true)
	if ret:initView() then
		return ret
    end
    return nil
end

function TheHeavensFightLogCell:initView()
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.m_rewardData = {}
	self:createRewardTableView()
	
    return true
end

function TheHeavensFightLogCell:refreshCell(data, idx)
	self.m_data = data
	
	self:setLogDesc(data)
	self.ui.m_titleNode:setVisible(data.index == "0")
	local descStr = getDateTime(data.time,"%Y-%m-%d %H:%M:%S")
	local icon = ""
	local rewardTitleStr = getLang("52645229")
	self.ui.m_monterTypeSpr:setVisible(false)
	if data.index ~= "0" then
		descStr = string.format("%s %s",descStr, getLang("52691134", data.index))
		local mData = self.thCtrl:getMonsterById(data.monsterId)
		icon = (mData and mData.cfg) and mData.cfg.icon or ""
		local monster_type = (mData and mData.cfg) and mData.cfg.monster_type or ""
		local monsterFrame = CCLoadSprite:call("getSF", self.thCtrl:getMonsterTypePic(monster_type) .. ".png" )
		if monsterFrame then
			self.ui.m_monterTypeSpr:setSpriteFrame(monsterFrame)
			self.ui.m_monterTypeSpr:setVisible(true)
		end
	else
		rewardTitleStr = getLang("52691135")
		descStr = string.format("%s %s",descStr, getLang("52691133"))
		local landCfg = self.thCtrl:getLandCfgById(data.landId)
		icon = landCfg and landCfg.icon or ""
		local nameStr = landCfg and getLang(landCfg.name) or ""
		self.ui.m_lbTitle:setString(nameStr)
	end
	self.ui.m_lbTime:setString(descStr)
	local frame = CCLoadSprite:call("getSF", icon .. ".png" )
	if frame then
		self.ui.m_icon:setSpriteFrame(frame)
		CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_icon, 90, true)
	end
	self.ui.m_lbReward:setString(rewardTitleStr)
	self.m_rewardData = self:getDropRewards(data)
    self.m_rewardTableView:reloadData()
	self.ui.m_infoReward:setVisible(not table.isNilOrEmpty(self.m_rewardData))
	local posy = table.isNilOrEmpty(self.m_rewardData) and 145 or 285
	self.ui.m_info:setPositionY(posy)
	local cellHeight = posy+6
	self.ui.m_cellBG0:setVisible(data.fightResult == "0" and data.index ~= "0")
	self.ui.m_cellBG1:setVisible(data.fightResult == "1" and data.index ~= "0")
	self.ui.m_cellBG:setVisible(data.index == "0")
	if data.index == "0" then
		cellHeight = cellHeight + 30
		self.ui.m_titleNode:setPositionY(cellHeight)
		self.ui.m_cellBG:setContentSize(cc.size(520,cellHeight+5))
	else
		self.ui['m_cellBG'..data.fightResult]:setContentSize(cc.size(520,cellHeight))
	end
	self.ui.m_pLayer:setContentSize(cc.size(540, cellHeight+20))
end

function TheHeavensFightLogCell:setLogDesc(data)
	local text = self:getLogDesc(data)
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

function TheHeavensFightLogCell:getLogDesc(data)
	local text = ""
	if data.index == "0" then
		text = getLang("52027187")
	else
		local mData = self.thCtrl:getMonsterById(data.monsterId)
		local name = (mData and mData.cfg) and mData.cfg.name or ""
		if data.fightResult == "0" then -- 输
			text = getLang("52027189",getLang(name))
		else
			text = getLang("52027188",getLang(name))
		end 
	end
	return text
end

function TheHeavensFightLogCell:getDropRewards(data)
	local total = {}
	local function getRewardTbl(infoStr)
		if not string.isNilOrEmpty(infoStr) then
			local rwdTbl = string.split(infoStr, "|")
			for key, value in pairs(rwdTbl or {}) do
				local tempTbl = string.split(value, ";")
				if not table.isNilOrEmpty(tempTbl) then 
					local itemid = tempTbl[1]
					local isItemBling = self.thCtrl:isBlingItem(itemid)
					local itemNum = tonumber(tempTbl[2])
					if itemNum > 0 then
						local rData = {type=getRewardType(itemid), value={itemId= itemid,num=itemNum},showNumType=2,isBling=isItemBling}
						table.insert(total, rData)
					end
				end
			end
		end
		return total
	end
	
	getRewardTbl(data.rewardInfo)
	return total
end

---------------------------- 奖励单元 start----------------------------
local TheHeavensRewardCellSuper = Drequire("game.TheHeavens.TheHeavensRewardCell")
local TheHeavensRewardCell = class('TheHeavensRewardCellV2', TheHeavensRewardCellSuper)
function TheHeavensRewardCell:create(data, idx)
    local ret = TheHeavensRewardCell.new()
	Drequire("game.TheHeavens.TheHeavensRewardCell_ui"):create(ret)
	if ret:initView(data, idx) then
		return ret
    end
    return nil
end

function TheHeavensRewardCell:setData(info, idx, iconSize)
	TheHeavensRewardCellSuper.setData(self, info, idx, iconSize)
end

function TheHeavensRewardCell:initView(data, idx)
	TheHeavensRewardCellSuper.initView(self, data, idx)
	self.ui.m_lblName:setContentSize(cc.size(60, 20))
	return true
end
---------------------------- 奖励单元 end----------------------------

function TheHeavensFightLogCell:gridAtIndex(tab, idx)
	if (idx >= #self.m_rewardData) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_rewardData[idx + 1]
	if cell then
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

function TheHeavensFightLogCell:numberOfCellsInTableView(tab)
	return #self.m_rewardData
end

function TheHeavensFightLogCell:numberOfGridsInCell(tab)
	return 1
end

function TheHeavensFightLogCell:gridSizeForTable(tab)
	return 85, 85
end

function TheHeavensFightLogCell:createRewardTableView()
	self.ui.m_nodeTableView:removeAllChildren()
	local listSize = self.ui.m_nodeTableView:getContentSize()

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_rewardTableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_rewardTableView:setDelegate(delegate)
	self.m_rewardTableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.ui.m_nodeTableView:addChild(self.m_rewardTableView)

	self.m_rewardTableView:reloadData()
end

return TheHeavensFightLogCell
