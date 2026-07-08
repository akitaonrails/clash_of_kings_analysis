--圣诞特惠商店界面
local ChristmasSale2021Shop = class("ChristmasSale2021Shop", cc.Layer)

function ChristmasSale2021Shop:ctor(size)
    self.ctrl = require("game.activity.ChristmasSale2021.ChristmasSale2021Ctl").getInstance()
end
function  ChristmasSale2021Shop:create(size)
    local view = ChristmasSale2021Shop.new(size)
    Drequire("game.activity.ChristmasSale2021.ChristmasSale2021Shop_ui"):create(view, 0, size)
    if view:initNode() then return view end
end
function ChristmasSale2021Shop:initNode()
    self:refreshUI()
    return true
end

function ChristmasSale2021Shop:getStoreData()
    --排序
    table.sort(self.ctrl.mallInfo,function (a,b)
        local curTimesA = tonumber(a.curTimes)
        local limitTimesA = tonumber(a.limitTimes)
        local curTimesB =  tonumber(b.curTimes)
        local limitTimesB = tonumber(b.limitTimes)
        local orderA = curTimesA == limitTimesA and 1 or 0
        local orderB = curTimesB == limitTimesB and 1 or 0
        if orderA ~= orderB then
            return orderA < orderB
        else
            return tonumber(a.index) < tonumber(b.index)
        end
    end)
    --分组
    local data = {}
    
    for i,v in ipairs(self.ctrl.mallInfo) do
        local index = math.floor((i - 1)/4) +1
        if not data[index]then
            data[index] = {}
        end
        v.order = i
        table.insert( data[index],v)
    end
    return data
end

function ChristmasSale2021Shop:refreshUI()
    self.ui.m_lbScore:setString(getLang("9461728",self.ctrl.curPoints))
    self.ui.m_lbGold:setString(getLang("140550",self.ctrl.totalGold))
    local offest = self.ui.m_tbList:getContentOffset()
    self.ui:setTableViewDataSource("m_tbList", self:getStoreData())
    if offest.y <= 0 then
        self.ui.m_tbList:setContentOffset(cc.p(offest.x,offest.y))
     end
end

function ChristmasSale2021Shop:onEnter()
    registerScriptObserver(self, self.refreshUI, "ChristmasSale2021_refresh")
end

function ChristmasSale2021Shop:onExit()
   unregisterScriptObserver(self, "ChristmasSale2021_refresh")
end

return ChristmasSale2021Shop
