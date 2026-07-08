local WorldCupPlaceBetConfirmDlg = class("WorldCupPlaceBetConfirmDlg", PopupBaseView)

function WorldCupPlaceBetConfirmDlg:create(content,confirm)
    local view = WorldCupPlaceBetConfirmDlg.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupPlaceBetConfirmDlg_ui"):create(view, 1)
    view:initView(content,confirm)
	return view
end

function WorldCupPlaceBetConfirmDlg:initView(content,confirm)
    --self.ui.m_desLab:setString(content)
    
	local richText = IFHyperlinkText:call("create", content, cc.size(400,0), true)
	richText:setAnchorPoint(ccp(0.5, 0.5))
	self.ui.m_desLab:getParent():addChild(richText)
	richText:setPosition(self.ui.m_desLab:getPosition())

    self.confirm = confirm
     CCCommonUtilsForLua:setButtonTitle(self.ui.m_pYesBtn, getLang("623484"))
end

function WorldCupPlaceBetConfirmDlg:onConfirm()
    local cb = self.confirm
    if cb then
        -- cc.CallFunc:create 返回的是 userdata，不能当 Lua 函数用 () 调用，需 execute
        if type(cb) == "function" then
            cb()
        elseif cb.execute then
            cb:execute()
        end
    end
    self:call("closeSelf")
end

function WorldCupPlaceBetConfirmDlg:onCancel()
   
    self:call("closeSelf")
end

return WorldCupPlaceBetConfirmDlg