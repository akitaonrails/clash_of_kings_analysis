local CivilizationTimeLimitedInfoCell =
    class(
    "CivilizationTimeLimitedInfoCell",
    function()
        return cc.Layer:create()
    end
)

function CivilizationTimeLimitedInfoCell:create(idx)
    local view = CivilizationTimeLimitedInfoCell.new()
    Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedInfoCell_ui"):create(view, 0)
    return view
end

function CivilizationTimeLimitedInfoCell:refreshCell(info, idx)
    dump(info, "CivilizationTimeLimitedInfoCell:refreshCell " .. idx)
    if idx % 2 == 0 then
        self.ui.m_bg:setVisible(false)
    else
        self.ui.m_bg:setVisible(true)
    end
    self.ui.m_titleNode:removeAllChildren()
    self.ui.m_labelName:setString("")
    self.ui.m_labelScore:setString("")
    if info.go and info.gopos then
        self.m_go = info.go
        self.m_gopos = info.gopos
        if info.type == "0" then
            self.ui.m_btnNode:setVisible(false)
            local viewSize = self.ui.m_titleNode:getContentSize()
            local text = "<s " .. info.size .. "><c " .. info.color .. ">" .. getLang(info.des)
            local title = IFHyperlinkText:call("create", text, cc.size(viewSize.width, 0), true)
            title:setPosition(viewSize.width / 2, viewSize.height / 2)
            self.ui.m_titleNode:addChild(title)
        else
            self.ui.m_btnNode:setVisible(true)
            self.ui.m_labelName:setString(getLang(info.des))
        end
    else
        self.ui.m_btnNode:setVisible(false)
        if info.type == "0" then
            self.ui.m_btnNode:setVisible(false)
            local viewSize = self.ui.m_titleNode:getContentSize()
            local text = "<s " .. info.size .. "><c " .. info.color .. ">" .. getLang(info.des)
            local title = IFHyperlinkText:call("create", text, cc.size(viewSize.width, 0), true)
            title:setPosition(viewSize.width / 2, viewSize.height / 2)
            self.ui.m_titleNode:addChild(title)
        elseif info.type == "1" then
            local tbl = CCCommonUtilsForLua:getPropDictByIdGroup("fortress_event_fen", info.des)
            if tbl.para2 then
                self.ui.m_labelName:setString(getLang(tbl.name, getLang(tbl.para1), tbl.para2))
            else
                self.ui.m_labelName:setString(getLang(tbl.name, getLang(tbl.para1)))
            end
            local scoreStr = ""
            if show == "0" then
                scoreStr = "-" .. tbl.points
            else
                scoreStr = "+" .. tbl.points
            end
            self.ui.m_labelScore:setString(scoreStr)
        end
    end
end

function CivilizationTimeLimitedInfoCell:onClickBtn()
    if self.m_go and self.m_gopos then
        if self.m_go == "time_event_des" then
            local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedDesView").create()
            PopupViewController:addPopupView(view)
        elseif self.m_go == "time_event_info" then
            local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedDetailView").create(self.m_gopos)
            PopupViewController:addPopupView(view)
        end
    end
end

return CivilizationTimeLimitedInfoCell
