-- 宣战列表
local FactionCtrIns = require("game.NewWorld.FactionController").getInstance()
local FactionKingdomPublicityAnnounceView = class("FactionKingdomPublicityAnnounceView",
    function()
        return PopupBaseView:create()
    end
)
FactionKingdomPublicityAnnounceView.__index = FactionKingdomPublicityAnnounceView

function FactionKingdomPublicityAnnounceView:create(param)
    local view = FactionKingdomPublicityAnnounceView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FactionKingdomDeclareSelectView.ccbi", 0, nil,true,
    { "onClickCloseBtn", "onClickConfirm" })
    if view:initView(param) then
        return view
    end
end

function FactionKingdomPublicityAnnounceView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_infoList", 
    "game.NewWorld.kingdomInfo.FactionKingdomPublicityAnnounceCell", 
    1, 5, "FactionKingdomDeclareSelectCell")
end

function FactionKingdomPublicityAnnounceView:initView(param)
    registerTouchHandler(self)
    gNotifierCenter:listen(FactionCtrIns.m_refreshServerFightInfoKey, self.refreshView, self)
    self:initTableViewByOwner()
    self.m_data = param
    self.ui.m_kingdomLbl:setString(getLang("671967"))
    self.ui.m_signLbl:setString(getLang("671969"))
    self.ui.m_buffLbl:setString(getLang("52248265"))
    self.ui.m_tipNumLbl:setVisible(false)

    local info = FactionCtrIns:getFactionKingdomInfoData()
    self.m_fightState = FactionCtrIns:checkShowBattleRank()

    if self.m_fightState then
        self.ui.m_scoreLbl:setString(getLang("133114"))
    else
        self.ui.m_scoreLbl:setString(getLang("671968"))
    end

    self:updateViewByStage()

    local serverId = param.info.fightServerId or param.info.serverId
    self.ui.m_titleName:setString('#' .. getLang("671966", serverId))
    
    if param.okBtnName then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, param.okBtnName)
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang("confirm"))
    end
    
    local curKing = tonumber(serverId)
    FactionCtrIns:reqServerFightInfo(curKing)

    return true
end

function FactionKingdomPublicityAnnounceView:updateViewByStage()

    self.ui.m_buffLbl:setVisible(false)
    self.ui.m_scoreLbl:setPositionX(0)
end

function FactionKingdomPublicityAnnounceView:onEnter()
end

function FactionKingdomPublicityAnnounceView:onExit()
end

function FactionKingdomPublicityAnnounceView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function FactionKingdomPublicityAnnounceView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bgNode, x, y) then
        self.touchType = 1
    end
    return true
end

function FactionKingdomPublicityAnnounceView:onTouchMoved(x, y)

end

function FactionKingdomPublicityAnnounceView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bgNode, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

function FactionKingdomPublicityAnnounceView:onClickCloseBtn()
    PopupViewController:call("removeLastPopupView")
end

function FactionKingdomPublicityAnnounceView:onClickConfirm()
    local data = self.m_data
    PopupViewController:call("removeLastPopupView")
    if data.messagePosted then
        gNotifierCenter:trigger(data.messagePosted, data.info)
    end
end

function FactionKingdomPublicityAnnounceView:refreshView(tbl)
    self.m_attServerArr = tbl.attServerArr
    if table.isNilOrEmpty(self.m_attServerArr) then
        self.ui.m_noDataDes:setString(getLang('52248097'))
        return
    end
    local newTbl = {}
    local myInfo = nil
    local index = nil
    for i, v in pairs(self.m_attServerArr) do
        v.rankInfo = i
        v.m_fightState = self.m_fightState
        v.fightScore = tonumber(v.fightScore)
        if v.isDef == "1" then
            myInfo = v
            index = i
        end
    end
    if index then
        table.remove(self.m_attServerArr, index)
    end

    if self.m_fightState then
        table.sort(self.m_attServerArr, function(a, b)
            local aRank = atoi(a.rank)
            local bRank = atoi(b.rank)
            if aRank == 0 or bRank == 0 then
                if aRank == bRank then
                    return atoi(a.faction) < atoi(b.faction)
                else
                    return bRank == 0
                end
            else
                return aRank < bRank
            end
        end)
    else
        table.sort(self.m_attServerArr, function(a, b)
            if a.kingdomScore ~= b.kingdomScore then
                return atoi(a.kingdomScore) > atoi(b.kingdomScore)
            else
                return atoi(a.faction) < atoi(b.faction)
            end
        end)
    end
    self.m_attServerArr[#self.m_attServerArr + 1] = myInfo
    self.ui:setTableViewDataSource("m_infoList", self.m_attServerArr)
end

return FactionKingdomPublicityAnnounceView