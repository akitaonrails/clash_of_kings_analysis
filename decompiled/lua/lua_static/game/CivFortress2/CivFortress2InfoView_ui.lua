----------------------------
-- Author: Elex
-- Date: 2018-12-04 Tuesday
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
local CivFortress2InfoView_ui = class("CivFortress2InfoView_ui")

--#ui propertys


--#function
function CivFortress2InfoView_ui:create(owner, viewType, paramTable)
	local ret = CivFortress2InfoView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("CivFortress2InfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivFortress2InfoView_ui:initLang()
end

function CivFortress2InfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortress2InfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivFortress2InfoView_ui:onLvUpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLvUpButtonClick", pSender, event)
end

function CivFortress2InfoView_ui:onEnterButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEnterButtonClick", pSender, event)
end

function CivFortress2InfoView_ui:onMoveButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoveButtonClick", pSender, event)
end

function CivFortress2InfoView_ui:onUpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpButtonClick", pSender, event)
end

function CivFortress2InfoView_ui:onCancelButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelButtonClick", pSender, event)
end

function CivFortress2InfoView_ui:onCancelRemoveButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelRemoveButtonClick", pSender, event)
end

function CivFortress2InfoView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function CivFortress2InfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.CivFortress2.CivFortress2InfoCell", 1, 6, "CivFortress2InfoCell")
end

function CivFortress2InfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivFortress2InfoView_ui

