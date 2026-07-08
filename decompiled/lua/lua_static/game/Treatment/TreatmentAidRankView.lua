-- 援助复活
local TreatmentAidRankView = class('TreatmentAidRankView', PopupBaseView)
local TreatmentAidRankCell = class('TreatmentAidRankCell', CCTableViewCell)

function TreatmentAidRankView:ctor(viewSize)
	Drequire("game.Treatment.TreatmentAidRankView_ui"):create(self,0,viewSize)
	self.ctrl = require("game.Treatment.TreatmentCtl").getInstance()
end

function TreatmentAidRankView:create(param)
    local view = TreatmentAidRankView.new()
	if view:initView(param) then 
    	return view 
    end
end

function TreatmentAidRankView:initView(param)
	self.param = param
	self.rankArray = {}
	self:initTableView()
	self:updateView()
	self:getRankData()
	return true
end

function TreatmentAidRankView:updateView()
	self.ui.m_descLabel:setString(getLang("52661619"))
	local count = self.ctrl:getPotionNum()
	local desc = getLang("52661616")
	local iconStr = self.ctrl:getCostItemPic(self.param.viewTreatmentType)
	self.ctrl:addAndUpdOwnNode({baseNode=self.ui.m_numNode,icon = iconStr,iconMaxSize=60,descFontSize=24,desc=desc,count=count})

	local height = self.m_tableView:getContentSize().height
    local offset = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    local height2 = self.m_tableView:getContentSize().height
    offset.y = offset.y - (height2 - height)
    self.m_tableView:setContentOffset(offset)
end

function TreatmentAidRankView:initTableView()
	self.ui.m_listNode:removeAllChildren()
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(cc.size(size.width,size.height))
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
end

function TreatmentAidRankView:gridAtIndex(tab, idx)
    local index = idx+1
	if index > #self.rankArray then
		return 
	end
	local cell = tab:dequeueGrid()
    local itemdata = self.rankArray[index]
    if not cell then 
        cell = TreatmentAidRankCell:create(itemdata, index) 
    else 
        cell:refreshCell(itemdata, index)
    end	
	return cell
end

function TreatmentAidRankView:numberOfCellsInTableView()
   return  #self.rankArray
end

function TreatmentAidRankView:numberOfGridsInCell(tab)
	return 1
end

function TreatmentAidRankView:gridSizeForTable()
    return 640, 90
end

function TreatmentAidRankView:onEnter()
	self:setTitleName(getLang("52661608"))
	gNotifierCenter:listen("Treatment_openAidConfirm", self.openAidConfirm, self)
	gNotifierCenter:listen("TreatmentAid_refreshpotionNum", self.refreshpotionNum, self)
end

function TreatmentAidRankView:onExit()
	gNotifierCenter:ignore("Treatment_openAidConfirm", self.openAidConfirm, self)
	gNotifierCenter:ignore("TreatmentAid_refreshpotionNum", self.refreshpotionNum, self)
end

function TreatmentAidRankView:openAidConfirm(tbl)
	local view = Drequire("game.Treatment.TreatmentAidConfirm"):create({rankInfo = tbl, treatmentInfo = self.param, rankData = self.rankData})
    PopupViewController:addPopupView(view)
end

function TreatmentAidRankView:refreshpotionNum(tbl)
	if tbl and tbl.potion then
		self.ctrl:setPotionNum(tbl.potion)
	end
	self:getRankData()
end

function TreatmentAidRankView:getRankData()
	local cmdname = "clashCivilizationPotion.aidInfo"
	if self.param.viewTreatmentType == 2 then
		cmdname = "throneFight2026.aidInfo"
	end
	utils.requestServer(cmdname, nil, nil, function ( tbl )
        self:rankDataSuccess(tbl)
	end, true)
end

function TreatmentAidRankView:rankDataSuccess(tbl)
	self.rankData = tbl
	local rankMap = {}
	for key, value in pairs(tbl.array or {}) do
		if atoi(value.total) > 0 then
			table.insert(rankMap, value)
		end
	end
	self.ui.m_lbNoData:setVisible(#rankMap <= 0)
    if not rankMap then
        LuaController:flyHint("", "", getLang("138130"))
        return
    end
	table.sort(rankMap,function(a, b)
		if a.total == b.total then
            return tonumber(a.total) < tonumber(b.total)
        else
            return atoi(a.rank) < atoi(b.rank)
        end
	end)
	self.rankArray = rankMap
	if tbl.facadeUser and self.param.viewTreatmentType==1 then
		local _timeMax = tbl.timeMax
		local serverId = self:getFacadeServerId()
		table.insert(self.rankArray, {uid = "", name = getLang("52661628"), serverId = serverId, isFacadeUser = true, time = tbl.facadeUser, timeMax = _timeMax})
	end

	self:updateView()
end

function TreatmentAidRankView:getFacadeServerId()
	local srcServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
    return srcServerId
end

----------------- TreatmentAidRankCell start-----------------------
function TreatmentAidRankCell:create(info, idx)
    local cell = TreatmentAidRankCell.new()
    CCBLoadFile('TreatmentAidRankCell', cell)
    cell:initCell(info, idx)
    return cell
end

function TreatmentAidRankCell:initCell(info, idx)
	self:refreshCell(info, idx)
end

function TreatmentAidRankCell:refreshCell(info, idx)
    self.m_info = info
	self.m_idx = idx

	self.m_rankLabel:setString(idx)
	local isFacadeUser = info.isFacadeUser == true
	self.m_headNode:removeAllChildren()
	local pic = info.pic
	if not pic or pic == "0" then
		pic = "g044.png"
	else
		pic = pic .. ".png"
	end
	local picfraId = info.picfraId or ""
	local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, pic, picfraId, 0, 55)
	self.m_headNode:addChild(head)
	self.m_pNameLabel:setString(info.name)
	local serverId = info.serverId or ""
	local kingdomStr = string.format("%s#%s", getLang("105047"), serverId)
	if isFacadeUser then
		kingdomStr = string.format("%s#%s", getLang("105047"), serverId)
	end
	self.m_pKingdomLabel:setString(kingdomStr)
	local numStr = isFacadeUser and string.format("%s/%s", info.time, getLang("115822")) or string.format("%s/%s", info.time, info.timeMax)
	self.m_numLabel:setString(numStr)
	local totalStr = isFacadeUser and getLang("115822") or CC_CMDITOA(info.total)
	self.m_sNumLabel:setString(totalStr)

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local uid = playerInfo:getProperty("uid")
	self.m_supportBtn:setVisible(info.uid ~= uid)
	local canSupport = true
	if not isFacadeUser then
		canSupport = atoi(info.time) < atoi(info.timeMax)
		local opacity = canSupport and 255 or 80
		self.m_supportSpr:setOpacity(opacity)
	end
	self.m_supportBtn:setEnabled(canSupport)
end

function TreatmentAidRankCell:onClickPicBtn(pSender, event)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    dict:setObject(CCString:create(self.m_info.uid), "uid")
    LuaController:call("openPopViewInLua", dict)
end

function TreatmentAidRankCell:onClickSupport(pSender, event)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	gNotifierCenter:trigger("Treatment_openAidConfirm",self.m_info)
end
----------------- TreatmentAidRankCell end-----------------------

return TreatmentAidRankView