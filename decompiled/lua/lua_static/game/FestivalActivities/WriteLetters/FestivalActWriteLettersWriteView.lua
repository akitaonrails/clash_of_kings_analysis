local FestivalActWriteLettersWriteView = class("FestivalActWriteLettersWriteView", function( )
	  return PopupBaseView:create()
end)

function FestivalActWriteLettersWriteView:ctor(data, ccb_ui)

    self.data = data
	self.COUNT = 6
	self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
end

function FestivalActWriteLettersWriteView:create(data, ccb_ui)
	local view = FestivalActWriteLettersWriteView.new(data, ccb_ui)
	ccb_ui = ccb_ui or "game.FestivalActivities.WriteLetters.FestivalActWriteLettersWriteView_ui"
	Drequire(ccb_ui):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActWriteLettersWriteView:initNode( )


   registerTouchHandler(self)
    self.controller:resetWriteLettersDefault()
     --CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("101274"))     
    
	 --self.ui.m_getButton:setVisible(false)

	 --创建输入框
	 for i=1,3 do
	 	local lineNum = {1,1,3}
	 	local title = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.controller.actId,"para1")
	     local palceStr = {"",getLang(title),""}
	 	 self:createMultiLineEditBox(self.ui["m_input"..i],i,palceStr[i],lineNum[i])	 	
	 	
	 	
	 end
     

	  self.ui:setTableViewDataSource("m_tableview", self.controller.descs )
     

	  self:refreshUI()
	  self:refreshContext()

	return true
end




function FestivalActWriteLettersWriteView:createMultiLineEditBox(parentNode,index,palceStr,lineNum)
    local size = parentNode:getContentSize()
     self["editBox"..index] = InputFieldMultiLine:call("create", size, "", 18)
    self["editBox"..index]:call("setAddH", 0)
    self["editBox"..index]:call("setMaxChars", 200)
    self["editBox"..index]:call("setLineNumber", lineNum)
    self["editBox"..index]:call("setFontColor", cc.c3b(147, 147, 147))	
    self["editBox"..index]:call("setSwallowsTouches", false)
    self["editBox"..index]:call("setMoveFlag", true)
    self["editBox"..index]:call("setcalCharLen", true)
    --editBox:call("setOnlySingleLine", true)
    --self["editBox"..index]:call("setPlaceHolder", palceStr)
    self["editBox"..index]:setPosition(ccp(0, 0))
    self["editBox"..index]:setAnchorPoint(ccp(0, 0))
    self["editBox"..index]:call("setText",palceStr) 
    parentNode:addChild(self["editBox"..index])

   
end



function FestivalActWriteLettersWriteView:refreshUI( ... )
	-- body
	  if self.controller.rewards[self.controller.curRewardIndex] then
	  	  self.ui:setTableViewDataSource("m_listTableView", self.controller.rewards[self.controller.curRewardIndex].items )
	  end    
	
	 self["editBox1"]:call("setText",self.controller.curContactName) 
     --self.ui.m_lbContact:setString( self.controller.curContactName)

    
     self.ui.m_lbLimit:setString(getLang("681385",self.controller.dailyWrite,self.controller.dailyWriteLimit))

     self.ui.m_sendBtn:setEnabled(self.controller.dailyWriteLimit > self.controller.dailyWrite)


end
function FestivalActWriteLettersWriteView:refreshSearchPlayer(ref)
	  if not ref then return end
	  local  data = dictToLuaTable(ref)
	 
      self.controller.curContactName = data.name
      self.controller.curContactUid = data.uid
      self["editBox1"]:call("setText",self.controller.curContactName) 
end

function FestivalActWriteLettersWriteView:refreshContext( ... )
	-- body
	 local desc = self.controller.descs[self.controller.curDescIndex] == nil and "" or getLang(self.controller.descs[self.controller.curDescIndex])
     self["editBox3"]:call("setText",desc) 

end

function FestivalActWriteLettersWriteView:setContactDefault(name,uid)
	-- body
	self.controller.curContactName = name
     self["editBox1"]:call("setText",self.controller.curContactName) 
    
     self.controller.curContactUid = uid

end


function FestivalActWriteLettersWriteView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		return true
	end
	return false
end


function FestivalActWriteLettersWriteView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActWriteLettersWriteView:onClickContact( ... )
	      local view = Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersContacts"):create()
    PopupViewController:call("addPopupView", view)   
end 
function FestivalActWriteLettersWriteView:onClickExplore( ... )	

  --  if self["editBox1"]:call("getText") =="" then
		-- LuaController:flyHint("","",getLang("681487"))
	 --    return
  --  end
  --  self.controller:reqExplore(self["editBox1"]:call("getText"))

    local view = Drequire("game.FestivalActivities.FestivalActSearchPlayerView"):create()
    PopupViewController:call("addPopupView", view)   
  
end

function FestivalActWriteLettersWriteView:onClickChange( ... )
	-- body
	local view = Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersSelectReward"):create()
    PopupViewController:call("addPopupView", view)   
end
function FestivalActWriteLettersWriteView:onClickSend( ... )
	-- body
	
	if self.controller.dailyWriteLimit > self.controller.dailyWrite then
        
        if self["editBox1"]:call("getText") =="" then
			LuaController:flyHint("","",getLang("681487"))
			return
		end
		
		if self["editBox3"]:call("getText") == "" then
			LuaController:flyHint("","",getLang("681394"))
			return
		end

		if self["editBox2"]:call("getText") =="" then
			LuaController:flyHint("","",getLang("681393"))
			return
		end
		local curContactUid = self.controller.curContactUid
      
		self.ui.m_sendBtn:setEnabled(false)
		--验证搜索
		self.controller:reqExplore(self["editBox1"]:call("getText"),function ( tbl )
			-- body
			
			if tbl.userData then
				---搜索成功		
				self.controller:reqWriteLetters(curContactUid, self["editBox3"]:call("getText"),self.controller.rewards[self.controller.curRewardIndex].rewardId, self["editBox2"]:call("getText"))
			else
				---搜索失败
				--self["editBox1"]:call("setText","")
			end

		end)

		
	end
	
end

function FestivalActWriteLettersWriteView:onEnter( )
	 
	
    registerScriptObserver(self, self.refreshContext, "FestivalActWriteLettersWriteCell_touch")
    registerScriptObserver(self,self.refreshUI, "FestivalActWriteLettersWriteView_refresh")

    registerScriptObserver(self,self.refreshSearchPlayer, "FestivalActSearchPlayerCell_touch")

end



function FestivalActWriteLettersWriteView:onExit( )
     unregisterScriptObserver(self, "FestivalActWriteLettersWriteView_refresh")
     unregisterScriptObserver(self, "FestivalActWriteLettersWriteCell_touch")
     unregisterScriptObserver(self, "FestivalActSearchPlayerCell_touch")
end




return FestivalActWriteLettersWriteView