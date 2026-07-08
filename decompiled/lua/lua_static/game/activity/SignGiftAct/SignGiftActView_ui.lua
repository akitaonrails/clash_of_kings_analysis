----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local SignGiftActView_ui = class("SignGiftActView_ui")

--#ui propertys


--#function
function SignGiftActView_ui:create(owner, viewType, paramTable)
	local ret = SignGiftActView_ui.new()
	CustomUtility:LoadUi("SignGiftActView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SignGiftActView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "9461838")
	LabelSmoker:setText(self.m_lb2, "9461839")
	LabelSmoker:setText(self.m_lb3, "9461840")
end

function SignGiftActView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SignGiftActView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SignGiftActView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function SignGiftActView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.SignGiftAct.SignGiftActCell", 1, 10, "SignGiftActCell")
end

function SignGiftActView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SignGiftActView_ui

