local KingdomWarDiceTaskCell =
    class(
    "KingdomWarDiceTaskCell",
    function()
        return cc.Layer:create()
    end
)

function KingdomWarDiceTaskCell:create(idx)
    local view = KingdomWarDiceTaskCell.new()
    Drequire("game.activity.KingdomWar.KingdomWarDiceTaskCell_ui"):create(view, 0)
    return view
end

function KingdomWarDiceTaskCell:refreshCell(info, idx)
    self.missionId = info.missionId
    local mission_k1 = CCCommonUtilsForLua:call("getPropById", info.missionId, "mission_k1")
    local mission_limit = CCCommonUtilsForLua:call("getPropById", info.missionId, "mission_limit")
    if info.hasDone == mission_limit then
        info.process = mission_k1
    end
    self.ui.m_labelScore:setString(info.hasDone.."/"..mission_limit)
    self.ui.m_labelName:setString(getLang(CCCommonUtilsForLua:call("getPropById", info.missionId, "name"), mission_k1).."("..info.process.."/"..mission_k1..")")
    if CCCommonUtilsForLua:call("getPropById", self.missionId, "gotype") == "0" then
        self.ui.m_gotoBtn:setVisible(false)
    else
        self.ui.m_gotoBtn:setVisible(true)
    end
end

function KingdomWarDiceTaskCell:onCilckGoto()
    local gotype = CCCommonUtilsForLua:call("getPropById", self.missionId, "gotype")
    local go = CCCommonUtilsForLua:call("getPropById", self.missionId, "go")
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(gotype, go)
end

return KingdomWarDiceTaskCell
