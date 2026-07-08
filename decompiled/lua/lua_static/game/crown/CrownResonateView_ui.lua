----------------------------
-- Author: Elex
-- Date: 2025-09-04 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local CrownResonateView_ui = class("CrownResonateView_ui")

--#ui propertys


--#function
function CrownResonateView_ui:create(owner, viewType, paramTable)
	local ret = CrownResonateView_ui.new()
	CustomUtility:LoadUi("CrownResonateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CrownResonateView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "671831")
	LabelSmoker:setText(self.m_descLabel, "671833")
	LabelSmoker:setText(self.m_descLabel2, "671834")
	LabelSmoker:setText(self.m_reteDesc, "671835")
	ButtonSmoker:setText(self.m_okButton, "671832")
	ButtonSmoker:setText(self.m_btnChange, "671835")
	ButtonSmoker:setText(self.m_btnBuff, "5600226")
end

function CrownResonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownResonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrownResonateView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function CrownResonateView_ui:onOKButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOKButtonClick", pSender, event)
end

function CrownResonateView_ui:onClickGetGoods1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetGoods1", pSender, event)
end

function CrownResonateView_ui:onClickGetGoods2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetGoods2", pSender, event)
end

function CrownResonateView_ui:onChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeClick", pSender, event)
end

function CrownResonateView_ui:onBuffClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuffClick", pSender, event)
end

function CrownResonateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.crown.CrownResonateCell", 0, 4, "CrownResonateCell")
	TableViewSmoker:createView(self, "m_tableViewBuff", "game.crown.CrownResonateBuffCell", 1, 6, "CrownResonateBuffCell")
end

function CrownResonateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CrownResonateView_ui

