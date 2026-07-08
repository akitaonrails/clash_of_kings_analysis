local LibaoGroupShowView = class("LibaoGroupShowView",
	function()
        return cc.Node:create() 
	end
)
LibaoGroupShowView.__index = LibaoGroupShowView

local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
local LuaGoldExchangeCommonCell = Drequire("game.LiBao.LuaGoldExchangeCommonCell")

function LibaoGroupShowView.createGetMoreGroupBtn(showType)
    local menuItem = cc.ControlButton:create()
    menuItem:setPreferredSize(cc.size(300, 62))
    if showType == 0 then
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","btn_dark_blue.png"), CCControlStateNormal);
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","btn_dark_blue_grey.png"), CCControlStateHighlighted);
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","btn_dark_blue.png"), CCControlStateDisabled);
    else
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","btn_dark_blue_grey.png"), CCControlStateNormal);
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","btn_dark_blue.png"), CCControlStateHighlighted);
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","btn_dark_blue.png"), CCControlStateDisabled);
    end

    menuItem:setTitleTTFSizeForState(24, CCControlStateNormal)
    menuItem:setTitleTTFSizeForState(24, CCControlStateHighlighted)
    menuItem:setTitleTTFSizeForState(24, CCControlStateDisabled)

    return menuItem
end

local offset = 8
function LibaoGroupShowView.getCellHeight(itemData, cellHeight)
    return #itemData.groupItemList * cellHeight + offset * 2
end

function LibaoGroupShowView:onCleanup()
    if not table.isNilOrEmpty(self.cellArr) then
        local libaoCtrlIns = LiBaoController.getInstance()
        for _,v in ipairs(self.cellArr) do
            libaoCtrlIns:releaseCellToFactory(v)
            v:removeFromParentAndCleanup(false)
        end
    end
end

function LibaoGroupShowView:ctor(params)
    -- self这个node的位置在整体的中间下方
    self.itemData = params.itemData
    self.showType = params.showType or 0
    self.cellWidth = params.cellWidth
    self.parentNode = params.parentNode
    self.cellArr = {}
    local cellHeight = params.cellHeight
    dump(params, "LibaoGroupShowView params is: ", 10)
    -- 下方有20jian
    local height = offset
    -- local cellSize = cc.size(640, 70)
    -- for key, group_item in pairs(self.itemData.groupItemList) do
    for i = #self.itemData.groupItemList, 1, -1 do
        local group_item = self.itemData.groupItemList[i]
        local cell
        if params.notUseFactory then
            cell = LuaGoldExchangeCommonCell.new({itemData = group_item, showType = self.showType})
        else
            cell = LiBaoController.getInstance():getCellFromFactory({itemData = group_item, showType = self.showType}, nil , 5)
            table.insert(self.cellArr, cell)
        end
        -- LuaGoldExchangeCommonCell.new({itemData = group_item, showType = self.showType})
        local cellSize = cell:getContentSize()
        self:addChild(cell)
        if not self.cellWidth then
            self.cellWidth = cellSize.width
        end
        cell:setPositionX(0 - cellSize.width*0.5)
        cell:refresh({itemData = group_item, parentNode = self.parentNode})
        cell:setPositionY(height)
        cell:addGroupIconParticle()
        height = height + cellHeight
    end


    height = height + offset

    if self.showType ~= 0 then  
        local img = CCLoadSprite:call("createScale9Sprite", "scale9ColorFrame.png")
        img:setContentSize(cc.size(self.cellWidth, height))
        local cbf1 = cc.blendFunc(gl.SRC_ALPHA, gl.ONE) --GL_ONE, can't find
        img:setBlendFunc(cbf1)
        
        img:setAnchorPoint(cc.p(0.5, 0))
        img:setColor(cc.c3b(54, 235, 255))
    
        -- img:setPosition(cc.p(self.viewSize.width*0.5, listHeight*0.5))
        self:addChild(img)
    end 
   
    self.cellHeight = height
    registerNodeEventHandler(self)
	return self
end


return LibaoGroupShowView