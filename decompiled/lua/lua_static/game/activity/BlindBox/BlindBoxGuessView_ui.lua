----------------------------
-- Author: Elex
-- Date: 2022-02-18 Friday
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
local BlindBoxGuessView_ui = class("BlindBoxGuessView_ui")

--#ui propertys


--#function
function BlindBoxGuessView_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxGuessView_ui.new()
	CustomUtility:LoadUi("BlindBoxGuessView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BlindBoxGuessView_ui:initLang()
end

function BlindBoxGuessView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxGuessView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxGuessView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function BlindBoxGuessView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.BlindBox.BlindBoxAvatarCell", 0, 10, "BlindBoxAvatarCell")
end

function BlindBoxGuessView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BlindBoxGuessView_ui

