local FlowerMemberView = class("FlowerMemberView", PopupBaseView)

function FlowerMemberView:create()
    local view = FlowerMemberView.new()
    Drequire("game.flower.FlowerMemberView_ui"):create(view, 1)
    if view:initView() then return view end
end

function FlowerMemberView:ctor()
    self.ctrl = require("game.flower.FlowerController").getInstance()
end

function FlowerMemberView:initView()
    self.ui.m_listView._saveOriginOffset = true
    return true
end

local function sortFunc(m1, m2)
    if m1 and m2 then
        if atoi(m1.beautyValue) ~= atoi(m2.beautyValue) then
            return atoi(m2.beautyValue) < atoi(m1.beautyValue)
        else
            return atoi(m2.rank) < atoi(m1.rank)
        end
    else
        return true
    end
end

function FlowerMemberView:refreshView(params)
    if params then
        local data = dictToLuaTable(params)
        if data.array then
            table.sort(data.array, sortFunc)
            self.ui:setTableViewDataSource("m_listView", data.array)
        end
    end
end

function FlowerMemberView:onEnter()
    self.ctrl:getMemberData()
    registerScriptObserver(self, self.refreshView, "MSG.FLOWER.MEMBER")
end

function FlowerMemberView:onExit()
    unregisterScriptObserver(self, "MSG.FLOWER.MEMBER")
end

function FlowerMemberView:tableCellTouched(tab, cell)
    if cell and cell.info then
        local uid = cell.info.uid
        local name = cell.info.name
        local beauty = cell.info.beautyValue
        local pic = cell.info.pic
        local picVer = cell.info.picVer
        local picfraId = cell.info.picfraId
        local view = Drequire("game.flower.FlowerSendView"):create(uid, name, beauty, pic, picVer, picfraId)
        PopupViewController:addPopupInView(view)
    end
end

return FlowerMemberView