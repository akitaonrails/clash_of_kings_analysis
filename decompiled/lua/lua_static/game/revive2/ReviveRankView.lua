--[[ 
    流亡者之塔--排行榜
 ]]

 local ReviveRankView = class("ReviveRankView", function() return PopupBaseView:create() end)
 ReviveRankView.__index = ReviveRankView
 local ReviveController = require("game.revive2.ReviveController").getInstance()
 
 -- -------------------------------------------------------------
 function ReviveRankView:create(type)
    local view = ReviveRankView.new()
	Drequire("game.revive2.ReviveRankView_ui"):create(view, 0)
    if view:initView(type) then
        return view
    end
    return nil
end

function ReviveRankView:initView(type)
    Dprint("ReviveRankView:initView", type)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    self.v_type = type
    if type == 0 then       --蜡烛排行榜
        self:setTitleName(getLang("145014"))    --145014=捐献排行
    elseif type == 1 then   --死兵排行榜
        self:setTitleName(getLang("145015"))    --145015=死亡排行
    end

    self.ui.m_labelEmpty:setVisible(false)
    ReviveController:reqRank(type)
    return true
end

function ReviveRankView:refresh(dict)
    if dict then
        local _data = dictToLuaTable(dict)
        dump(_data, "ReviveRankView:refresh")

        self.ui.m_labelRank:setString(getLang("138013", _data.myRanking))


        for k,v in pairs(_data.serverRanking) do
            if self.v_type == 0 then       --蜡烛排行榜
                v.num = v.useItemSum
            elseif self.v_type == 1 then   --死兵排行榜
                v.num = v.deadSum
            end
        end
        self.ui.m_labelEmpty:setVisible((not _data.serverRanking) or #_data.serverRanking < 1)
        self.ui:setTableViewDataSource('m_tableView', _data.serverRanking)
    end
end

function ReviveRankView:onEnter()
    registerScriptObserver(self, self.refresh, "ReviveRankView:refresh")
end

function ReviveRankView:onExit()
    unregisterScriptObserver(self, "ReviveRankView:refresh")
end

return ReviveRankView