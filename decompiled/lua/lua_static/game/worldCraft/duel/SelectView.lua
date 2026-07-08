local SelectView = class("SelectView", PopupBaseView)

function SelectView:create(pointId, externData)
    local view = SelectView.new(pointId, externData)
    Drequire("game.worldCraft.duel.SelectView_ui"):create(view, 1)
    if view:initView() then return view end
end

function SelectView:ctor(pointId, externData)
    self.pointId = pointId
    self.externData = externData
    self.sUid = ""
    self.player = nil
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function SelectView:initView()
    self.ctrl:reqDuelSelect(self.pointId)
    self.ui.m_listView._saveOriginOffset = true
    
    self:showBase()
    self:showDuelEffect()
    
    registerTouchHandler(self)

    return true
end

function SelectView:showBase()
    local build = self.ctrl:getBuildConfig(self.pointId)
    if build then
        self.ui.m_nameText:setString(getLang(build.name))
        self.ui.m_descText:setString(getLang(build.desc))
    end
end

function SelectView:showDuelEffect()
    local effect = self.ctrl:getDuelEffect(self.pointId, self.externData.win)
    if table.getn(effect) == 2 then
        replaceRichText(self.ui.m_duelText1, effect[1], 666, true, false)
        replaceRichText(self.ui.m_duelText2, effect[2], 888, true, false)
    end
end

function SelectView:refreshView(param)
    self.ui.m_okBtn:setEnabled(true)

    local data = dictToLuaTable(param)

    if data.sUid then self.sUid = data.sUid end
    local function selectCb(uid) return self.sUid == uid end

    if data.player and table.getn(data.player) > 0 then
        self.player = {}

        for _, user in ipairs(data.player) do
            user.scb = selectCb
            table.insert(self.player, user)
        end
        dump(self.player)
        self.ui:setTableViewDataSource("m_listView", self.player)
    end

    if table.getn(self.player or {}) == 0 then
        self.ui.m_noDataText:setString(getLang("45000363"))
    end
end

function SelectView:onEnter()
    registerScriptObserver(self, self.refreshView, "msg.craft.duelSelect")
    registerScriptObserver(self, self.refreshView, "msg.craft.duelSpecify")
end 

function SelectView:onExit()
    unregisterScriptObserver(self, "msg.craft.duelSelect")
    unregisterScriptObserver(self, "msg.craft.duelSpecify")
end

function SelectView:tableCellTouched(tab, cell)
    if cell and cell.info and cell.info.uid then
        self.sUid = cell.info.uid
        CCSafeNotificationCenter:postNotification("msg.craft.select")
    end
end

function SelectView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function SelectView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:call("closeSelf")
end

function SelectView:onClickLater()
    self:call("closeSelf")
end

function SelectView:onClickOk()
    if self.sUid ~= "" then
        self.ui.m_okBtn:setEnabled(false)

        local specifyName = ""
        for _, user in ipairs(self.player or {}) do
            if user.uid == self.sUid then
                specifyName = user.name
                break
            end
        end

        self.ctrl:duelSpecify(self.pointId, self.sUid, specifyName)
    end
end

return SelectView