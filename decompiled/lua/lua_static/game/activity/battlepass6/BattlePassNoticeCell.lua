
--battlepassnotice 幸运之星cell
local BattlePassNoticeCell = class("BattlePassNoticeCell", Drequire("game.activity.battlepass6.BattlePassBoxCell"))

function BattlePassNoticeCell:create()
    local view = BattlePassNoticeCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"BattlePassNoticeCell.ccbi",0,cellSize,true)
    return view
end

function BattlePassNoticeCell:getshowText(info)
    self.showText = getLang("671620", "<$ name>", "<$ item>") 
end


return BattlePassNoticeCell