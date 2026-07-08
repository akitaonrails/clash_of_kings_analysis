local MonthCardShowItemCell = class("MonthCardShowItemCell",
	function()
        return cc.Layer:create() 
	end
)
MonthCardShowItemCell.__index = MonthCardShowItemCell

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function MonthCardShowItemCell.getCellSize()
    return cc.size(514, 74)
end

function MonthCardShowItemCell:ctor(params)
    local  proxy = cc.CCBProxy:create()
    local ccbiUrl = "ccbi/MonthCardShowItemCell.ccbi"
    local  ccbNode  = CCBReaderLoad(ccbiUrl, proxy, self)
    if(nil == ccbNode) then
        dump("~~~~~~~~~~~~~~MonthCardShowItemCell load ccb error")
        return
    end
    local function setAllVisisble(node)
        local childTable = node:getChildren()
        node:setVisible(true)
        for i = 1, #childTable do
            setAllVisisble(childTable[i])
        end
    end
    setAllVisisble(ccbNode)

    self:addChild(ccbNode)
    self.ccbNode = ccbNode
    local nodeSize = self.m_contentNode:getContentSize()
    self.cellSize = nodeSize
    self:setContentSize(self.cellSize)

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.iconWidth = self.m_iconTouchBg:getContentSize().width * self.m_iconTouchBg:getScale()
    self:refresh(params)
    
    if self.m_spriteRedLine then 
        self.m_spriteRedLine:setVisible(false)
    end
	return self
end

function MonthCardShowItemCell:refresh(params)
    self.itemData = params.itemData
    LibaoCommonFunc.createItemInfoShow(self.itemData, self.m_iconNode, self.iconWidth - 10, self.m_nameLabel, self.m_numLabel)

    --月卡经验
    if params.itemData and params.itemData.itemId == MONTHCARD_EXP_TYPE then
        local icon = CCLoadSprite:createSprite("month_exp.png")
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 58, true)
        self.m_iconNode:removeAllChildren()
        self.m_iconNode:addChild(icon)
        self.m_nameLabel:setString(getLang("350127"))
        self.m_nameLabel:setVisible(true)
    end
end

function MonthCardShowItemCell:onTouchBegan(x, y)
    -- dump(" MonthCardShowItemCell:onTouchBegan ~~~~~ ")
    self.touchMoved = true
    if self:isVisible(true) and touchInside(self, x, y) then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        return true
    end

    return false
end

function MonthCardShowItemCell:onTouchMoved(x, y)
    -- dump(" MonthCardShowItemCell:onTouchMoved ~~~~~ ")
    if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        self.touchMoved = true
    end
end

function MonthCardShowItemCell:onTouchEnded(x, y)
    -- dump(" MonthCardShowItemCell:onTouchEnded ~~~~~ ")
    if self.touchMoved == false then
        if self.itemData.type == 1 then
            return
        end
        local flyStr = ""
        if tonumber(self.itemData.type) == 1 then
            flyStr = CCCommonUtilsForLua:call("getResourceNameByType", self.itemData.itemId)
        else
            local name = getLang(CCCommonUtilsForLua:call("getPropById", self.itemData.itemId, "name"))
            if name ~= "" then
                local description = getLang(CCCommonUtilsForLua:call("getPropById", self.itemData.itemId, "description"))
                flyStr = name.."\n"..description
            end
        end

        if flyStr ~= "" then
            LuaController:flyHint("", "", flyStr)
        end
    end
end


return MonthCardShowItemCell