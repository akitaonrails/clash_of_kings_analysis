--[[ 
    最强王国选国家前往
    @author: Awen
    @date: 2021-12-01
 ]]
local FortressSelKingdomDialog = class("FortressSelKingdomDialog", function() return PopupBaseView:create() end)

function FortressSelKingdomDialog.create(actId, countryData)
    local view = FortressSelKingdomDialog.new()
    Drequire("game.fortress.FortressSelKingdomDialog_ui"):create(view, 0)
    view:initView(actId, countryData)
    return view
end

function FortressSelKingdomDialog:initView(actId, countryData)
    self.actId = actId
    registerTouchHandler(self)

    local selfServerId = FortressController.getInstance():getMyOwnServerId()
    self.countryData = {}
    for i,v in ipairs(countryData or {}) do
        if atoi(selfServerId) ~= atoi(v.serverid) then
            v.parent = self
            v.isSelect = false
            table.insert(self.countryData, v)
        end
    end
    
    local obj = ActivityController:call("getActObj", self.actId)
    if obj then
        -- 图标
        local spr = nil
        local sf = obj:getIconFrame()
        if sf then
            spr = cc.Sprite:createWithSpriteFrame(sf)
        else
            spr = CCLoadSprite:call("createSprite", "Ativity_iconLogo_1.png")
        end
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 130, true)
        self.ui.m_nodeIcon:addChild(spr)

        -- 广告图
        local spr = nil
        local sf = obj:getAdFrame()
        if sf then
            spr = cc.Sprite:createWithSpriteFrame(sf)
        else
            spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        end
        spr:setPositionX(230)
        local nodesize = self.ui.m_nodeAd:getContentSize()
        local nodeClip = CCClipNode:call("create", nodesize.width, nodesize.height)
        local tnode = tolua.cast(nodeClip, "cc.Node")
        tnode:addChild(spr)
        self.ui.m_nodeAd:addChild(tnode)
    end

    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.m_tabView = require("game.utility.TableViewMultiCol").new(self.ui.m_nodeList:getContentSize())
    self.m_tabView:setDelegate(delegate)
   	self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_nodeList:addChild(self.m_tabView)
    self.m_tabView:reloadData()

    self.ui.m_btnGo:setEnabled(false)
end

function FortressSelKingdomDialog:gridSizeForTable( tab, idx )
	return 220, 160
end

function FortressSelKingdomDialog:gridAtIndex( tab, idx )
	if idx >= #self.countryData then 
		return nil
	end
    idx = idx + 1
	local cell = tab:dequeueGrid()
	local data = self.countryData[idx]

	if cell then
		local node = cell:getChildByTag(666)
		if node then node:refreshCell(data, idx) end
	else
	 	local node = Drequire("game.fortress.FortressKingdomCell"):create(data, idx)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end

	return cell
end

function FortressSelKingdomDialog:numberOfCellsInTableView( tab )
	return math.ceil(#self.countryData / 2)
end

function FortressSelKingdomDialog:numberOfGridsInCell( multiTable )
	return 2
end

function FortressSelKingdomDialog:onClickBtnClose()
    self:closeSelf()
end

function FortressSelKingdomDialog:onTouchCell(idx)
    self.selectIdx = idx
    self.ui.m_btnGo:setEnabled(true)
end

function FortressSelKingdomDialog:onClickBtnGo()
    if nil ~= self.selectIdx then
        self.ui.m_btnGo:setEnabled(false)
        if CCCommonUtilsForLua:call("isKuaFuWangZhan") == false and self.selectIdx <= #self.countryData then
            local serverId = atoi(self.countryData[self.selectIdx].serverid)
            GlobalData:call("shared"):getProperty("playerInfo"):setProperty("currentServerId", serverId)

            local point = WorldController:call("getIndexByPoint", cc.p(600, 600))
            if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
                WorldMapView:call("gotoTilePoint", atoi(point))
            else
                SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, atoi(point))
            end
            PopupViewController:call("forceClearAll", true)
        end
    end
end

function FortressSelKingdomDialog:getNodeList()
    return self.ui.m_nodeList
end

-------------------------------------------------------------- 
function FortressSelKingdomDialog:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_nodeBg, x, y) == false then
        return true
    end
    return false
end

function FortressSelKingdomDialog:onTouchMoved(x, y)
end

function FortressSelKingdomDialog:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_nodeBg, x, y) == false then
        self:closeSelf()
    end
end

return FortressSelKingdomDialog