
local SkyCityShopSpriteCell = class("SkyCityShopSpriteCell",
	function()
		return CCTableViewCell:new()
	end
)
SkyCityShopSpriteCell.__index = SkyCityShopSpriteCell

local SkyCityShopClubInfoView = class("SkyCityShopClubInfoView", 
function() 
    return PopupBaseView:create()
end
)


function SkyCityShopClubInfoView:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "Common_666")
    local view = SkyCityShopClubInfoView.new()
    Drequire("game.SkyCity.Shop.SkyCityShopClubInfoView_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

function SkyCityShopClubInfoView:initView(data)
    self.ctl = Drequire("game.SkyCity.Shop.SkyCityShopController").getInstance()
    self.data = data

    self.ui.m_title:setString(getLang("672526"))
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_spriteBtn, getLang("52691809"))
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_iconsBtn, getLang("672529"))
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_usersBtn, getLang("672530"))
    local tWidth = 214
    local defaultTag = 1
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.data.itemId))
    local isDecorationsSeason = toolInfo and toolInfo:getProperty("type")==116 or false
    local isShowSp = false
    if data.bg_banner and data.bg_banner ~= "" then
        self.m_spArray = string.split(data.bg_banner, "|")
        isShowSp = true
        self:initPageView(data)
    end

    if isShowSp == false or isDecorationsSeason==false then
        local one = isShowSp==false and isDecorationsSeason==false
        defaultTag = one and 3 or (isShowSp and 1 or 2)
        tWidth = one and 620 or 304

        self.ui.m_spriteBtn:setPreferredSize(cc.size(tWidth, 62))
        local spritePosX = isDecorationsSeason==false and -3 or -80
        self.ui.m_spriteBtn:setPositionX(spritePosX)
        self.ui.m_iconsBtn:setPreferredSize(cc.size(tWidth, 62))
        self.ui.m_iconsBtn:setAnchorPoint(cc.p(1, 0.5))
        self.ui.m_iconsBtn:setPositionX(3)
        self.ui.m_usersBtn:setPreferredSize(cc.size(tWidth, 62))
        local userPosX = isShowSp==false and isDecorationsSeason==false and -250 or -3
        self.ui.m_usersBtn:setPositionX(userPosX)
    end  
    self.ui.m_spriteBtn:setVisible(isShowSp)
    self.ui.m_iconsBtn:setVisible(isDecorationsSeason)
    if defaultTag == 1 then
        self.ui.m_spriteBtn:setEnabled(false)
        self:onSpritesClick()
    elseif defaultTag == 2 then
        self.ui.m_iconsBtn:setEnabled(false)
        self:onIconsClick()
    else
        self.ui.m_usersBtn:setEnabled(false)
        self:onUsersClick()
    end

    self:initHint(getLang("52691811"))
end

function SkyCityShopClubInfoView:initPageView(data)
    self.ui.m_pageNode2:removeAllChildren()
    if self.m_points then
        for i, v in ipairs(self.m_points) do
            v:removeFromParent()
        end
    end
    self.m_points = {}
    local spWidth = 0
    for i, v in ipairs(self.m_spArray) do
        local sp = CCLoadSprite:createSprite("Common666_fenye_da_toumingdu75%.png")
        table.insert(self.m_points, sp)
        self.ui.m_pageNode:addChild(sp, 10)
        spWidth = sp:getContentSize().width
    end
    local width = (spWidth + 20) * (#self.m_spArray-1)
    local nodeSize = self.ui.m_pageNode:getContentSize()
    for  i, v in ipairs(self.m_points) do
        v:setPosition(cc.p(nodeSize.width/2 + (-width/2 + (i-1) * 20), 0))
    end
    local function createFunc(index)
        if index >= 0 and index < #self.m_spArray then
        	return SkyCityShopSpriteCell.new():create(self.ui.m_pageNode2:getContentSize(), self.m_spArray[index+1])
        end
	end
    local function refreshFunc(cell, index)
        if index >= 0 and index < #self.m_spArray then
        	cell:setData(self.m_spArray[index+1])
        end
	end
    local function cellMoveEvent(cell, index)
        for  i, v in ipairs(self.m_points) do
            v:setColor(cc.c3b(0, 0, 0))
        end
        self.m_points[index+1]:setColor(cc.c3b(255, 255, 255))
	end
	local function touchMoveStar()
		-- body
	end
	self.m_tablePageView = Drequire("game.utility.TableViewPage").new({
		size          = self.ui.m_pageNode2:getContentSize(),
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		cellNum       = #self.m_spArray,
		cellSize      = self.ui.m_pageNode2:getContentSize(),
	})
    self.ui.m_pageNode2:addChild(self.m_tablePageView)
	self.m_tablePageView:setPosition(ccp(0,0))
end

function SkyCityShopClubInfoView:onIconsClick()
    -- dump(self.data)
    self.decorations = self.data.showBoxItems

    if not self.data.isSort then
        self.data.isSort = true
        local goodsctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
        table.sort(self.decorations, function(d1, d2)
            local goodsData1 = goodsctl:findConfigById(d1.value.id)
            local goodsData2 = goodsctl:findConfigById(d2.value.id)
            if tonumber(goodsData1.quality) == tonumber(goodsData2.quality) then
                return tonumber(goodsData1.id) < tonumber(goodsData2.id)
            end
            return tonumber(goodsData1.quality) < tonumber(goodsData2.quality)
        end)
    end
 
    -- local goodsctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
    -- local goodsData = goodsctl:findConfigById(self.data.itemId)

    -- if goodsData and goodsData.decorations then 
    --     -- local ornctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    --     local ids = string.split(goodsData.decorations, ";")
    --     for _, v in pairs(ids) do
    --         -- local config = ornctl:findConfigById(v)
    --         local goodsItemData = {}
	-- 	    goodsItemData.uidata = {}
	-- 	    goodsItemData.uidata.selected = false
	-- 	    goodsItemData.itemId = v
    --         table.insert(self.decorations, goodsItemData)
    --     end
    -- end

    -- dump(self.decorations)

    if  self.m_tableView == nil then 
        local delegate = {}
	    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

        local size = self.ui.m_listNode:getContentSize()
        self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
        self.m_tableView:setDelegate(delegate)
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        -- self.m_tableView:reloadData()
        self.ui.m_listNode:addChild(self.m_tableView)
    end

    self.m_tableView:setVisible(true)
    self.ui.m_userList:setVisible(false)
    self.ui.m_pageNode:setVisible(false)

    self.m_tableView:reloadData()

    self.ui.m_iconsBtn:setEnabled(false)
    self.ui.m_usersBtn:setEnabled(true)
    self.ui.m_spriteBtn:setEnabled(true)

    self.ui.m_usersTitle:setVisible(false)
end

function SkyCityShopClubInfoView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.decorations then return end
    
    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.SkyCity.Shop.SkyCityShopClubInfoIcon"):create() 
    end

    -- dump(self.decorations[luaIdx], "耍啊心")
    cell:refreshCell(self.decorations[luaIdx])
    return cell
end

function SkyCityShopClubInfoView:numberOfCellsInTableView()
    return math.ceil(#self.decorations / 4)
end

function SkyCityShopClubInfoView:numberOfGridsInCell()
    return 4
end

function SkyCityShopClubInfoView:gridSizeForTable()
    return 124, 124
end

function SkyCityShopClubInfoView:onUsersClick()
    if tonumber(self.data.status) < 3 then 
        LuaController:flyHint("", "", getLang("672531"))
        return
    end

    self.ui.m_iconsBtn:setEnabled(true)
    self.ui.m_spriteBtn:setEnabled(true)
    self.ui.m_usersBtn:setEnabled(false)

    if self.m_tableView then 
        self.m_tableView:setVisible(false)
    end
    self.ui.m_userList:setVisible(true)
    self.ui.m_pageNode:setVisible(false)
    self.ui.m_usersTitle:setVisible(true)

    if self.usersInfo == nil then 
        self.ctl:reqClubProductInfo(self.data.id, true)
        return
    end

    self.ui:setTableViewDataSource("m_userList", self.usersInfo)
end

function SkyCityShopClubInfoView:onUsersAddClick()
    self.ctl:reqClubProductInfo(self.data.id, true)
end

function SkyCityShopClubInfoView:refreshUserList()
    local data = self.ctl:getWinnerArrById(self.data.id)
    self.usersInfo = data.array
    if self.usersInfo then
        if not data.isOver then
            if #self.usersInfo > 0 and self.usersInfo[#self.usersInfo].type ~= 3 then
                table.insert(self.usersInfo, {type=3})
            end
        end
        self.ui:setTableViewDataSource("m_userList", self.usersInfo)
    end
end

function SkyCityShopClubInfoView:onEnter()
    registerScriptObserver(self, self.refreshUserList, "SkyCityShopClubInfoView:refreshUserList")
    registerScriptObserver(self, self.onUsersAddClick, "SkyCityShopClubInfoView:onUsersAddClick")
end

function SkyCityShopClubInfoView:onExit()
    unregisterScriptObserver(self, "SkyCityShopClubInfoView:refreshUserList")
    unregisterScriptObserver(self, "SkyCityShopClubInfoView:onUsersAddClick")
end

function SkyCityShopClubInfoView:onSpritesClick()
    self.ui.m_iconsBtn:setEnabled(true)
    self.ui.m_usersBtn:setEnabled(true)
    self.ui.m_spriteBtn:setEnabled(false)

    if self.m_tableView then 
        self.m_tableView:setVisible(false)
    end
    self.ui.m_userList:setVisible(false)
    self.ui.m_pageNode:setVisible(true)

    self.ui.m_usersTitle:setVisible(false)
end

function SkyCityShopClubInfoView:onCloseClick()
    self:call("closeSelf")
end

function SkyCityShopClubInfoView:initHint(str)
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_contentNode1:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_contentNode1:addChild(scrollView)
    self.m_scrollView = scrollView

    local ruleContent = cc.Label:createWithSystemFont(str, "Helvetica", 20, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
    return true
end

function SkyCityShopClubInfoView:onClickTip()
    self.ui.m_contentNode1:setVisible(not self.ui.m_contentNode1:isVisible())
    self.ui.m_viewContent:setVisible(not self.ui.m_viewContent:isVisible())
end

function SkyCityShopSpriteCell:create(size, name)
    self.m_size = size
	self:setContentSize(size)
	self.m_iconNode = cc.Node:create()
    self.m_iconNode:setPosition(size.width/2, size.height/2)
	self:addChild(self.m_iconNode)
	self:setData(name)
	return self
end

function SkyCityShopSpriteCell:setData(name)
	self.m_iconNode:removeAllChildren()
	local spr = CCLoadSprite:createSprite(name..".png")
	spr:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_iconNode:addChild(spr)
    local size = spr:getContentSize()
    if size.width > self.m_size.width then
        spr:setScale(self.m_size.width/size.width)
    end
end

return SkyCityShopClubInfoView