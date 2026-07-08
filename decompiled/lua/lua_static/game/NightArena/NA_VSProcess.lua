--[[ 
    决战暗影岛:蓄力进度条
    @author: Awen
 ]]
local superClass = require("game.CommonPopup.UiCompoentIcon")
local NA_VSProcess = class("NA_VSProcess",superClass)
local NA_Controller = require("game.NightArena.NA_Controller").getInstance()

function NA_VSProcess.create(iconSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "NightArenaUI_face")
    local view = NA_VSProcess.new(iconSize)
    Drequire("game.NightArena.NA_VSProcess_ui"):create(view, 0)
    view:initView(iconSize, contentSize)
    return view
end

function NA_VSProcess:initView(iconSize, contentSize)
	self:setContentSize(iconSize)
	self:setPosition(ccp(contentSize.width / 2 + 70, contentSize.height - 30))
	self:refreshView()
end

function NA_VSProcess:refreshView()
	local cur = NA_Controller.aHp or 0
	local max = NA_Controller.aSumHp or 1
	local process = math.min(1, cur / max)
	process = math.max(0, process)
	self.ui.m_labelProcess1:setString(string.format("%d/%d", cur, max))
	self.ui.m_sprProcess1:setScaleX(process)

	cur = NA_Controller.bHp or 0
	max = NA_Controller.bSumHp or 1
	process = math.min(1, cur / max)
	process = math.max(0, process)
	self.ui.m_labelProcess2:setString(string.format("%d/%d", cur, max))
	self.ui.m_sprProcess2:setScaleX(process)
end

function NA_VSProcess:onEnter()
	registerScriptObserver(self, self.refreshView, "NA_VSProcess:refreshView")
end

function NA_VSProcess:onExit()
	unregisterScriptObserver(self, "NA_VSProcess:refreshView")
end

return NA_VSProcess