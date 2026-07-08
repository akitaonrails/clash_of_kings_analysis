local SingleLinkedList = require("game.paoku.CommonUtil.SingleLinkedList")

local HpBarConfig = {
    {
        index = 1,
        spriteInnerName = "paoku_xiaoyouxi_xuetiao2_hong.png",
        spriteBgName = "paoku_xiaoyouxi_xuetiaodi2.png",
        showTime = 5,
        innerOffset = cc.p(-24.085, 1.107),
        innerScaleX = 2.4,
        -- isShow = true
    },
    {
        index = 2,
        spriteInnerName = "paoku_xiaoyouxi_xuetiao2_lv.png",
        spriteBgName = "paoku_xiaoyouxi_xuetiaodi2.png",
        showTime = 5,
        innerOffset = cc.p(-24.085, 1.107),
        innerScaleX = 2.4,
    }
}

local PaoKuHpBarSystem = class("PaoKuHpBarSystem")

function PaoKuHpBarSystem:create(ctrl)
    local com = PaoKuHpBarSystem.new()
    com:init(ctrl)
    return com
end

function PaoKuHpBarSystem:init(ctrl)
    self.m_ctrl = ctrl
    self.m_hpBarList = SingleLinkedList.new()
    self.m_hpBarCach = {}
end

function PaoKuHpBarSystem:reset()
    local array = {}
    self.m_hpBarList:traverse(function(value)
        table.insert(array, value)
    end)
    self.m_hpBarList:clear()
    for index, value in ipairs(array) do
        value:recycle()
    end
end

function PaoKuHpBarSystem:addHpBar(obj, config)
    local hpBar = nil
    if #self.m_hpBarCach > 0 then
        hpBar = table.remove(self.m_hpBarCach, #self.m_hpBarCach)
        hpBar:init(self, obj, config)
    else
        hpBar = Drequire("game.paoku.Hp.PaoKuHpbar"):create(self, obj, config)
    end
    hpBar.m_listNode = self.m_hpBarList:insertAtTail(hpBar)
end

function PaoKuHpBarSystem:update(dt)
    self.m_hpBarList:traverse(function(value)
        value:update(dt)
    end)
end

function PaoKuHpBarSystem:recycleHpBar(bar)
    if bar.m_listNode then
        self.m_hpBarList:removeNode(bar.m_listNode)
        bar.m_listNode = nil
    else
        self.m_hpBarList:removeByValue(bar)
    end
    table.insert(self.m_hpBarCach, bar)
end

function PaoKuHpBarSystem:getHpBarConfig(index)
    return clone(HpBarConfig[index])
end

function PaoKuHpBarSystem:showHpBar(obj, isDead)
    self.m_hpBarList:traverse(function(value)
        if obj == value.m_obj then
            value:show(true, isDead)
            return true
        end
    end)
end

function PaoKuHpBarSystem:recycleHpBarByObj(obj)
    self.m_hpBarList:traverse(function(value)
        if obj == value.m_obj then
            value:recycle()
            return true
        end
    end)
end

return PaoKuHpBarSystem