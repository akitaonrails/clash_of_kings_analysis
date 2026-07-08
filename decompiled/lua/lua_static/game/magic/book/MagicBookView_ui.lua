----------------------------
-- Author: Elex
-- Date: 2020-01-10 Friday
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
local MagicBookView_ui = class("MagicBookView_ui")

--#ui propertys


--#function
function MagicBookView_ui:create(owner, viewType, paramTable)
	local ret = MagicBookView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MagicBookView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MagicBookView_ui:initLang()
end

function MagicBookView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicBookView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicBookView_ui:onInfoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoButtonClick", pSender, event)
end

function MagicBookView_ui:onClickDrawList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDrawList", pSender, event)
end

function MagicBookView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function MagicBookView_ui:initTableView()
	TableViewSmoker:createView(self, "tbl_titleBtn", "game.magic.book.MagicBookIconCell", 0, 5, "MagicBookIconCell")
	TableViewSmoker:createView(self, "tbl_skill", "game.magic.book.MagicBookSkillCell", 1, 3, "MagicBookSkillCell")
	TableViewSmoker:createView(self, "tbl_jump", "game.magic.book.MagicBookJumpCell", 0, 3, "MagicBookJumpCell")
end

function MagicBookView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MagicBookView_ui

