----------------------------
-- Author: Elex
-- Date: 2018-08-03 Friday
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
local FourthAnniversaryRegisterView_ui = class("FourthAnniversaryRegisterView_ui")

--#ui propertys


--#function
function FourthAnniversaryRegisterView_ui:create(owner, viewType, paramTable)
	local ret = FourthAnniversaryRegisterView_ui.new()
	CustomUtility:LoadUi("FourthAnniversaryRegisterView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FourthAnniversaryRegisterView_ui:initLang()
end

function FourthAnniversaryRegisterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FourthAnniversaryRegisterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FourthAnniversaryRegisterView_ui:onClickRegister(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRegister", pSender, event)
end

function FourthAnniversaryRegisterView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.FourthAnniversary.FourthAnniversaryRewardCell", 0, 10, "FourthAnniversaryRewardCell")
end

function FourthAnniversaryRegisterView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FourthAnniversaryRegisterView_ui

