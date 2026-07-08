local VipStoreBuffView = class("VipStoreBuffView",
    function()
        return PopupBaseView:create()
    end
)
VipStoreBuffView.__index = VipStoreBuffView

---------------------------- itemBuffCell start ----------------------------
local ItemBuffcellSize = cc.size(640, 44)
local ItemBuffcell = class("ItemBuffcell",
    function()
        return CCTableViewCell:new() 
    end
)
ItemBuffcell.__index = ItemBuffcell

function ItemBuffcell:create(param)
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_VipStoreBuffViewCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("Lua_VipStorebuffCell loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self:addChild(nodeccb)

    self:refresh(param)
    return self
end

function ItemBuffcell:refresh(param)
    self.index = param.index
    self.itemData = param.itemData

    self.m_nameTxt:setString(getLang(self.itemData.name))

    local text = "+"..(self.itemData.value or 0)
    if self.itemData.buff_type ~= 1 then
        text = text .. "%"
    end
    self.m_valueTxt:setString(text)

    if self.index % 2 == 0 then
        -- self.m_bg0:setVisible(true)
        self.m_bg1:setVisible(false)
    else
        -- self.m_bg0:setVisible(false)
        self.m_bg1:setVisible(true)
    end
end

---------------------------- itemBuffCell ended ----------------------------

function VipStoreBuffView:create()
	local view = VipStoreBuffView.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function VipStoreBuffView:initView()
    if self:init(true, 0) == false then
		dump("VipStoreBuffView init error")
    	return false
	end
    
	self:setHDPanelFlag(true)
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 503, true)

	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local baseNode = cc.Node:create()
    self:addChild(baseNode)
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(realSize)
    baseNode:setPosition(cc.p(realSize.width * 0.5, 0))

    if self.m_bIsPad then
        baseNode:setScale(2.4)
        realSize.width = realSize.width/2.4
        realSize.height = realSize.height/2.4
    end
    local offsetH = 85
    local wallNode = cc.Node:create()
    wallNode:setPositionY(realSize.height)
    addWrapSprite(wallNode, "technology_09.png", realSize.height)
    baseNode:addChild(wallNode)

    local listNode = cc.Node:create()
    baseNode:addChild(listNode)
    self.listViewSize = cc.size(realSize.width, realSize.height - offsetH)
    listNode:setContentSize(self.listViewSize)
    listNode:setAnchorPoint(cc.p(0.5, 0))
    listNode:setPosition(cc.p(0, 0))
    self.m_listNode = listNode
    -- addTestLayerColor(listNode)
    self:setTitleName(getLang("9400878"))

    self:initData()
    return true
end

function VipStoreBuffView:onEnter()
end

function VipStoreBuffView:onExit()
end

function VipStoreBuffView:update()
	-- self:onTimer()
end

function VipStoreBuffView:initData()
    local buffIdList = {}
    local tmp = CCCommonUtilsForLua:getGroupByKey("svip_shop_buff")
    
    for _, data in pairs(tmp) do
        data.buff_num = tonumber(data.buff_num)
        data.buff_type = tonumber(data.buff_type) or 0
        data.rank = tonumber(data.rank) or 1
        buffIdList[data.item_id] = data
    end
    -- dump(buffIdList, " VipStoreBuffView initData ~~~~ 111111111111 ")

    local showList = {}
    self.dataList = {}

    local tbl = ToolController:getSellItemsByScaleType("13")
    local buffList = {}
    for _, sellItem in pairs(tbl) do
        if sellItem.m_type2 == 1 then
            local id = sellItem.m_id
            if buffIdList[id] then
                if sellItem.onsale == 0 and sellItem.m_totalBuy == 0 then
                else
                    local tmp = showList[buffIdList[id].name] or {}
                    tmp.name = buffIdList[id].name
                    if sellItem.m_totalBuy > 0 then
                        tmp.value = (tmp.value or 0) + buffIdList[id].buff_num
                    end
                    tmp.totalValue = (tmp.value or 0)+ buffIdList[id].buff_num
                    tmp.buff_type = buffIdList[id].buff_type
                    if tmp.rank then
                        if tmp.rank > buffIdList[id].rank then
                            tmp.rank = buffIdList[id].rank
                        end
                    else
                        tmp.rank = buffIdList[id].rank
                    end
                    showList[buffIdList[id].name] = tmp
                end
            end
        end
    end

    for key, data in pairs(showList) do
        self.dataList[#self.dataList + 1] = data
    end
    table.sort( self.dataList, function(a, b)
        return a.rank < b.rank
    end)

    if self.m_buffTableView then
        self.m_buffTableView:reloadData()
    else
        local function createFunc(index)
            local item = ItemBuffcell.new()
            return item:create({
                itemData = self.dataList[index + 1],
                index = index + 1,
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.dataList[index + 1],
                index = index + 1,
                })
        end

        local function _numFunc()
            return #self.dataList
        end
        -- local function _cellSizeFunc(view, index)
        --     return cc.size(self.listViewSize.width, self:getCellHeight(2, index+1))
        -- end
        self.m_buffTableView = require("game.utility.TableViewExt").new({
            size        = self.listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            -- cellSizeFunc = _cellSizeFunc,
            cellSize    = ItemBuffcellSize,
        })

        self.m_listNode:addChild(self.m_buffTableView)
    end
end
return VipStoreBuffView

