-- 首弹界面及右上礼包显示页面
local LuaGoldExchangeView_NEW = class("LuaGoldExchangeView_NEW",
    function()
        return PopupBaseView:create()
    end
)
LuaGoldExchangeView_NEW.__index = LuaGoldExchangeView_NEW

local libaoPngHeight = 570
function LuaGoldExchangeView_NEW:create(itemData)
	local view = LuaGoldExchangeView_NEW.new()
	if view:initView(itemData) == false then
		return nil
	end
  	return view
end

function LuaGoldExchangeView_NEW:initView(itemData)
	if self:init(true, 8) == false then
		dump("LuaGoldExchangeView_NEW init error")
    	return false	
	end

	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)
	local ccbNode = cc.Node:create()
	local viewSize = nil
	self:addChild(ccbNode)
	self.ccbNode = ccbNode

	local headHeight = 80
	if self.m_bIsPad then
		ccbNode:setScale(2.4)
		viewSize = cc.size(realSize.width/2.4, realSize.height/2.4)
		headHeight = 72
	else
		viewSize = realSize
	end
	self.viewSize = viewSize
	self:setTitleName(getLang("101221"))
	local bgNode = cc.Node:create()
	ccbNode:addChild(bgNode)
	CCCommonUtilsForLua:call("makeBatchBG", bgNode, viewSize, ccp(0, 0), 1)
	bgNode:setPosition(cc.p(0, 0))

	-- local HeadBg = CCLoadSprite:call("createSprite","UI_Gray_biaotilan.png")
	-- ccbNode:addChild(HeadBg)
	-- HeadBg:setPosition(cc.p(0, viewSize.height))
	-- HeadBg:setAnchorPoint(cc.p(0, 1))

    local path = "game.LiBao.LuaGoldExchangeAdView"
    local advNode = Drequire(path).new()
    ccbNode:addChild(advNode)
    advNode:setPosition(cc.p(viewSize.width/2, viewSize.height - libaoPngHeight - headHeight))

    local infoListNode = cc.Node:create()
    infoListNode:setContentSize(cc.size(viewSize.width, viewSize.height - libaoPngHeight - headHeight))
    ccbNode:addChild(infoListNode)
    self.m_infoListNode = infoListNode

    self:initTableView()
    return true
end

function LuaGoldExchangeView_NEW:onEnter()
    -- self:setTitleName(getLang("101221"))
	dump("LuaGoldExchangeView_NEW enter ~~~~~~~~~~~")
end

function LuaGoldExchangeView_NEW:onExit()
	dump("LuaGoldExchangeView_NEW onExit ~~~~~~~~~~~")
end

function LuaGoldExchangeView_NEW:update(dt)
	
end

function LuaGoldExchangeView_NEW:onCloseBtnClick()
	PopupViewController:call("removePopupView", self)
end


------------------------------------ itemCell Start ------------------------------------
local itemCell = class("itemCell", function()
    return CCTableViewCell:new()
end)

local itemCell2Size = cc.size(640, 118)
function itemCell:create(param)
    self:refresh(param)
    return self
end

function itemCell:refresh(param)
    if self.cell then
        self.cell:removeFromParent()
        self.cell = nil
    end
    self.itemData = param.itemData
    self.itemType = self.itemData.type
    -- if self.itemData.type ~= "3" then
    local cell = Drequire("game.LiBao.LuaGoldExchangeItemView_NEW").new(param)
    self:addChild(cell)
    self.cell = cell
    self:setContentSize(itemCell2Size)
    -- end
end
------------------------------------ itemCell Ended ------------------------------------

function LuaGoldExchangeView_NEW:initTableView()
    local list = LiBaoController.getInstance():getGoldExchangeList()
    local type1List = {}
    for key, item in pairs(list) do
        if item.type == "1" and item.popup_image ~= "hide" then
            type1List[#type1List+1] = item
        end
    end

    table.sort( type1List, function(a, b)
        return tonumber(a.dollar) < tonumber(b.dollar)
    end)

    local analyticID = GlobalDataCtr.getAnalyticID()
    --  analyticID == "mycard"
    --     or

    if analyticID == "gash"  then
        local tbl = {}
        tbl.id = "-1"
        tbl.type = "1"
        type1List[#type1List+1] = tbl
    end

    self.goldItemList = type1List

    if self.m_tableView then
        self.m_tableView:resetListByNumChange(#self.goldItemList)
    else
        -- self.rewardCellSize = {}
        local listViewSize = self.m_infoListNode:getContentSize()

        local function createFunc(index)
            return itemCell.new():create({
                itemData = self.goldItemList[index + 1]
                })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.goldItemList[index+1]
                })
        end

        local function cellSizeFunc(view, index)
            return itemCell2Size
        end

        self.m_tableView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellNum     = #self.goldItemList,
            cellSize    = itemCell2Size,
            cellSizeFunc = cellSizeFunc,
        })

        self.m_infoListNode:addChild(self.m_tableView)
    end
end

return LuaGoldExchangeView_NEW

