--回归活动
local ReturnActMainView = class("ReturnActMainView", function()
    return PopupBaseView:create() 
end)
local ReturnActMainCell = class("ReturnActMainCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)
function ReturnActMainView:ctor(data)
   self.uiLayer = {}
   self.data = data
end
function ReturnActMainView:create(data)
	local node = ReturnActMainView.new(data)
   utils.getExtendClass( "Template_ui" ):create(node,"ReturnActMainView.ccbi",0,nil,true,{})
	if node:initNode() then return node end
end
function ReturnActMainView:getData()
    return self.data 
end
function ReturnActMainView:initNode( )	
   self.curIndex = 0
   self:createHeadTB()
   return true
end
function ReturnActMainView:createHeadTB()
   self:refreshUI(1)
   Drequire("game.activity.ReturnAct.ReturnActBtnTB"):create({data = self:getData(),cellResName = "RebateAreaMainCell"},
   self.ui.m_headTableView, function (index)
      self.curIndex = index
      --刷新界面
      self:refreshUI(self.curIndex)
   end)

end

function ReturnActMainView:refreshUI(tag)
   local data = self:getData()
   if tag < 1 or tag > #data then
      return
   end
   if  not self.uiLayer[tag]  then
      self.uiLayer[tag] = Drequire( data[tag].view ):create(self.ui.m_contentNode:getContentSize())
      self.ui.m_contentNode:addChild(self.uiLayer[tag])
   else
      if self.uiLayer[tag].refreshUI then
         self.uiLayer[tag]:refreshUI()
      end
   end
   for i=1,#data do
      if self.uiLayer[i] then
         self.uiLayer[i]:setVisible(tag == i)
      end
   end
end
-- function ReturnActMainView:onCloseButtonClick( ... )
--       self:call("closeSelf")
-- end
function ReturnActMainView:onEnter( )  
  self:setTitleName(getLang("52247451"))
end

function ReturnActMainView:onExit( )
end
return ReturnActMainView