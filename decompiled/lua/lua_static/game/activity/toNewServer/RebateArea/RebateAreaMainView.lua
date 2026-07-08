local RebateAreaMainView = class("RebateAreaMainView", function()
    return PopupBaseView:create() 
end)

RebateAreaMainView.__index = RebateAreaMainView

function RebateAreaMainView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName","Rebate_face")
    Drequire("game.activity.toNewServer.RebateArea.RebateAreaMainView_ui"):create(self, 0)
    self.controller = require("game.activity.toNewServer.RebateArea.RebateAreaMainViewCtr").getInstance()
    
    self.uiLayer = {}
   

end

function RebateAreaMainView:create()
	local node = RebateAreaMainView.new()
	if node:initNode() then return node end
end

function RebateAreaMainView:initNode( )	
  self.curIndex = 0
  self.ui:setTableViewDataSource("m_headTableView",  self.controller:getData())
  
  local cell = self.ui.m_headTableView:cellAtIndex(0)
  if cell then
     self:tableCellTouched(self.ui.m_headTableView,cell)
  end
 
	return true
end


function RebateAreaMainView:tableCellTouched(tab, cell)
    
     if tab == nil or cell  == nil then
       return
     end
     local idx = cell:getIdx() +1
    
     if self.curIndex == idx then return end
     self.curIndex = idx
     
     self:refreshUI(self.curIndex)

     for i=1,#self.controller:getData() do
         local cell =  self.ui.m_headTableView:cellAtIndex(i-1)
         if cell then
            cell:setSelect(self.curIndex == i)
         end
         self.controller:getData()[i].isSelect  = self.curIndex == i
     end
     


end


function RebateAreaMainView:refreshUI(tag)
    local data = self.controller:getData()
    if tag < 1 or tag >  #data then
      return
    end
   
    if not data[tag] then
       return
    end   
    
    if  not self.uiLayer[tag]  then
        local ctl = require(data[tag].ctr):getInstance()
        self.uiLayer[tag] = Drequire( data[tag].view ):create(self.ui.m_contentNode:getContentSize(), ctl)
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


function RebateAreaMainView:onCloseButtonClick( ... )
      self:call("closeSelf")
end



function RebateAreaMainView:onEnter( )  
  self:setTitleName(getLang("9201047"))
   -- registerScriptObserver(self, self.refreshUI, "RebateAreaMainView_refresh")
   
  
end

function RebateAreaMainView:onExit( )
   -- unregisterScriptObserver(self, "RebateAreaMainView_refresh")
  
end


return RebateAreaMainView