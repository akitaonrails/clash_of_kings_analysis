--战技书主界面
local BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local BattleBookMainView = class("BattleBookMainView", function( )
	  return PopupBaseView:create()
end)
local Utils = Drequire('game.formationTrain.utils.Utils')

function  BattleBookMainView:ctor()
  
end

function BattleBookMainView:create()
	local view = BattleBookMainView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
	Drequire("game.BattleBook.BattleBookMainView_ui"):create(view, 0)
	if view:initNode() then return view end
end

function BattleBookMainView:initNode( ) 
	self.config = BattleBookCtl:getConfig()
	self.ui.m_pNodeBg:setZOrder(9999)
    return true
end
function BattleBookMainView:refreshUI()
   self.ui:setTableViewDataSource("m_tbView",self:getData())
end
function BattleBookMainView:getData()
	--三个一组
	local data = {}
	local booksUuid = BattleBookCtl:getCreateBookUuid() 
	local index 
	for i=1,self.config:getMaxBooksNum() do
		index = math.floor((i-1)/3) + 1
		if not data[index] then
			data[index] = {}
		end
		if booksUuid[i] then
			table.insert(data[index],booksUuid[i])
		else
			table.insert(data[index],"")--空槽位
		end
	end	
	return data
end


function BattleBookMainView:onEnter( )
	BattleBookCtl:reqData()
    self:setTitleName(getLang("361000"))
    BattleBookCtl:getEvent('msg_BattleBook_refresh'):add(self.refreshUI,self)
end
function BattleBookMainView:onExit( )
	BattleBookCtl:getEvent('msg_BattleBook_refresh'):remove(self.refreshUI,self)
end
return BattleBookMainView
