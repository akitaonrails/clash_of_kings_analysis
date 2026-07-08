--战技书 重命名
local  BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local BattleBookRename = class("BattleBookRename", Drequire("game.formationTrain.main.FTPageRename"))
local Utils = Drequire('game.formationTrain.utils.Utils')



function BattleBookRename:create(id, content, callBack)
	local view = BattleBookRename.new()
	Drequire("game.formationTrain.main.FTPageRename_ui"):create(view, 0)
	if view:initView(id,content,callBack) then
		return view
	end
	
end

function BattleBookRename:initView( id,content,callBack) 
	self.super.initView(self,id,content,callBack)
	self.ui.m_lblTitle:setString(getLang("361024"))
	self.ui.m_lblDesc:setString(getLang("361025"))
    return true
end
function BattleBookRename:onConfirmButtonClick(pSender, event)
	local content = self.m_editBox:getText()
	if content ~= '' then
		
		BattleBookCtl:reqChangeName(self.m_pageIdx, content)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang('9711864'))
	end
end
function BattleBookRename:changeName()
	-- 改名成功
	if self.m_callback then
		self.m_callback(self.m_pageIdx)
	end
	self:call("closeSelf")
end
function BattleBookRename:onEnter(  )
    BattleBookCtl:getEvent('msg_BattleBook_changename'):add(self.changeName,self)
end
function BattleBookRename:onExit(  )
    BattleBookCtl:getEvent('msg_BattleBook_changename'):remove(self.changeName,self)
end
return BattleBookRename