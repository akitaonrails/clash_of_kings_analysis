local YesNoDialogSuper = require("game.CommonPopup.YesNoDialog2")
local cusYesNoDialog = class("cusYesNoDialog",YesNoDialogSuper)
utils.cusYesNoDialog = cusYesNoDialog

function cusYesNoDialog.create(title, content, okCallback, btn_cfg)
	local view = cusYesNoDialog.new()
	Drequire("game.CommonPopup.YesNoDialog2_ui"):create(view, 0)
    view.m_btn_cfg = btn_cfg
    view:initView(title, content, okCallback)
  	return view
end

function cusYesNoDialog:initView(title, content, okCallback)
	YesNoDialogSuper.initView(self,title, content, okCallback)

    local btn_cfg = self.m_btn_cfg
    btn_cfg = btn_cfg or {
        {order=1,title='ok'},
        {order=2,title='cancel'},
    }

	local r = {
		{self.ui.m_btnCancel,btn_cfg[2].order == 1 and cc.p(self.ui.m_btnCancel:getPosition()) or cc.p( self.ui.m_btnOK:getPosition()),btn_cfg[2].title},
		{self.ui.m_btnOK,btn_cfg[1].order == 2 and cc.p(self.ui.m_btnOK:getPosition()) or cc.p(self.ui.m_btnCancel:getPosition()),btn_cfg[1].title},
	}

	for _,v in ipairs(r) do
		v[1]:setPosition(v[2])
		CCCommonUtilsForLua:setButtonTitle(v[1], v[3])
	end
end

return cusYesNoDialog