local FestivalActWriteLettersContacts = class("FestivalActWriteLettersContacts", function( )
	  return PopupBaseView:create()
end)

function FestivalActWriteLettersContacts:ctor()

   
	self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
end

function FestivalActWriteLettersContacts:create()
	local view = FestivalActWriteLettersContacts.new( )
	
	Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersContacts_ui"):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActWriteLettersContacts:initNode( )


     registerTouchHandler(self)
       self.controller:reqAllianceData()
      self.controller:reqFriendData()
	  self.controller.curContactType = 3
	 self.controller:refreshRecentContact()
     self.controller:refreshContactData()


      self:refreshUI()
     
	return true
end


function FestivalActWriteLettersContacts:showTableview()

   
    self.ui.m_nodeList:removeAllChildren()
    local titleCell = Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersContactsCell")
    --local  playerCell = Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersContactsPlayer")

        local listViewSize = self.ui.m_nodeList:getContentSize()

        local function _touchFunc(cell)
            cell:touchFunc()

        end

	    local function createFunc(index)  
             
            
            return titleCell:create(self.controller.contactsList[index+1])
           
	       
	    end

		local function refreshFunc(cell, index)	  
				
	    	cell:refreshCell(self.controller.contactsList[index+1],index)           
	    end

	    local function cellSizeFunc(view, index)
	    	 local item = self.controller.contactsList[index+1]
            
            return item.title ~=nil and cc.size(480,58) or  cc.size(480,130)
             
	    end

	    local function _numFunc()
			
	        return #self.controller.contactsList
	    end

	    self.m_tableView = require("game.utility.TableViewExt").new({
	            size        = listViewSize,
	            direction   = kCCScrollViewDirectionVertical,
	            createFunc  = createFunc,
	            refreshFunc = refreshFunc,
	            numFunc     = _numFunc,
	            cellSizeFunc = cellSizeFunc,
	            touchFunc = _touchFunc
	        })
	     self.ui.m_nodeList:addChild(self.m_tableView)       
   
end




function FestivalActWriteLettersContacts:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		return true
	end
	return false
end


function FestivalActWriteLettersContacts:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActWriteLettersContacts:onClickSave( ... )
	      PopupViewController:call("removePopupView", self)
          CCSafeNotificationCenter:postNotification("FestivalActWriteLettersWriteView_refresh")

end 
function FestivalActWriteLettersContacts:refreshUI( ... )
	-- body
		self:showTableview()
end
function FestivalActWriteLettersContacts:onEnter( )
	
 
     registerScriptObserver(self,self.refreshUI, "FestivalActWriteLettersContactsCell_touch")
end



function FestivalActWriteLettersContacts:onExit( )
      unregisterScriptObserver(self, "FestivalActWriteLettersContactsCell_touch")
end




return FestivalActWriteLettersContacts