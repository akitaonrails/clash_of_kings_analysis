-- 首弹界面及右上礼包显示页面
local LibaoFallsView = class("LibaoFallsView",
    function()
        return PopupBaseView:create()
    end
)
LibaoFallsView.__index = LibaoFallsView

function LibaoFallsView:create()
    local view = LibaoFallsView.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function LibaoFallsView:initView()
    if self:init(true, 8) == false then
        dump("LibaoFallsView init error")
        return false    
    end

    self:setHDPanelFlag(true)
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(realSize)
-- technology_09
    local ccbNode = cc.Node:create()
    self:addChild(ccbNode)
    local titleHight = 85
    if self.m_bIsPad then
        ccbNode:setScale(2.4)
        realSize = cc.size(realSize.width / 2.4 , realSize.height / 2.4)
        titleHight = 72
    else
        realSize = realSize
    end
    self.viewSize = cc.size(realSize.width , realSize.height- titleHight)
    ccbNode:setContentSize(self.viewSize)
    self.m_ccbNode = ccbNode
    addTestLayerColor(ccbNode)

    local wallNode = cc.Node:create()
    ccbNode:addChild(wallNode, -1)
    wallNode:setPosition(cc.p(self.viewSize.width*0.5, self.viewSize.height))

    addWrapSprite(wallNode, "technology_09.png", self.viewSize.height)

    self:setTitleName(getLang("101221"))  -- 101221=获得金币
    self:initTableView()
    self:registerTouchFuncs()

    return true
end

function LibaoFallsView:onEnter()
    dump("LibaoFallsView enter ~~~~~~~~~~~")
end

function LibaoFallsView:onExit()
    dump("LibaoFallsView onExit ~~~~~~~~~~~")
end


function LibaoFallsView:onTouchBegan(x, y)
    return true
end

function LibaoFallsView:onTouchMoved(x, y)

end

function LibaoFallsView:onTouchEnded(x, y)
end


function LibaoFallsView:update(dt)
    
end

function LibaoFallsView:onCloseBtnClick()
    PopupViewController:call("removePopupView", self)
end

--itemCell
local itemCell = class("itemCell", function()
    return CCTableViewCell:new()
end)
local itemCellSize = cc.size(640, 980)
local itemCell2Size = cc.size(640, 118)
function itemCell:create(param)
    -- package.loaded["game.LiBao.LuaGoldExchangeCommonCell"] = nil
    -- local cell = require("game.LiBao.LuaGoldExchangeCommonCell").new(param)
    -- self:addChild(cell)
    -- self.cell = cell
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
    if self.itemData.type ~= "3" then
        local cell = Drequire("game.LiBao.LuaGoldExchangeItemView_NEW").new(param)
        self:addChild(cell)
        self.cell = cell
        self:setContentSize(itemCell2Size)
    else
        local view = Drequire("game.LiBao.LibaoCommonView")

        local cell = view.new():create({
            viewSize = itemCellSize,
            showType = 2,
            itemData = self.itemData
        })
        self:addChild(cell)
        self.cell = cell
        self:setContentSize(itemCellSize)
        self.cell:refresh(param)
    end
end

function LibaoFallsView:initTableView()
    self.goldItemList = LiBaoController.getInstance():getCurLiBaoMapInLua(0)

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
     -- analyticID == "mycard"
    --     or 

    if analyticID == "gash" then
        local tbl = {}
        tbl.id = "-1"
        tbl.type = "1"
        type1List[#type1List+1] = tbl
    end

    for key, item in ipairs(type1List) do
        self.goldItemList[#self.goldItemList + 1] = item
    end

    if self.m_tableView then
        self.m_tableView:resetListByNumChange(#self.goldItemList)
    else
        -- self.rewardCellSize = {}
        local listViewSize = self.viewSize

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
            local data = self.goldItemList[index + 1]
            if data.type ~= "3" then
                return itemCell2Size
            else
                return itemCellSize
            end
        end

        self.m_tableView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellNum     = #self.goldItemList,
            cellSize    = itemCellSize,
            cellSizeFunc = cellSizeFunc,
        })

        self.m_ccbNode:addChild(self.m_tableView)
    end
end

return LibaoFallsView

