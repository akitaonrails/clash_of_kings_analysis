
------------------
--搜索领主 展示 界面--
----输入框，领主展示-----------
------------------
--------------
local FestivalActSearchPlayerCmd = class("FestivalActSearchPlayerCmd",LuaCommandBase)
function FestivalActSearchPlayerCmd.create(name,page,sameAlliance,callBack)	
	local ret = FestivalActSearchPlayerCmd.new()
	ret:initWithName("world.search.user")
	ret:putParam("name", CCString:create(name))
	ret:putParam("page", CCInteger:create(page))
	ret:putParam("sameAlliance", CCBool:create(sameAlliance))
	ret.callBack = callBack
	ret:send() 
end

function FestivalActSearchPlayerCmd:handleReceive( dict )
	local tbl = self:parseMsg(dict)	
	if type(tbl) == "boolean" then
       return tbl
    end
    if self.callBack then
       self.callBack(tbl)
    end
    return true
end


local  FestivalActAllianceMemberCmd = class("FestivalActAllianceMemberCmd", LuaCommandBase)
function FestivalActAllianceMemberCmd.create(allianceId,callBack)
    local ret = FestivalActAllianceMemberCmd.new(allianceId)
    ret:initWithName("al.rank") 
   
    ret:putParam("allianceId", CCString:create(allianceId))  
    ret.callBack = callBack
    ret:send()
end

function FestivalActAllianceMemberCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then       
        return tbl
    end
   
     if self.callBack then
     	self.callBack(tbl)
     end
    return true
end
------------------------------------------------
------------------------------------------------

local FestivalActSearchPlayerView = class("FestivalActSearchPlayerView", function( )
	  return PopupBaseView:create()
end)

function FestivalActSearchPlayerView:ctor(data)

  
end

function FestivalActSearchPlayerView:create(data)
     local view = FestivalActSearchPlayerView.new(data)
	 CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_middle")
	ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActSearchPlayerView_ui"
	Drequire(ccb_ui):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActSearchPlayerView:initNode( )

    local editSize = self.ui.m_searchNode:getContentSize()
	local editpic = CCLoadSprite:call("createScale9Sprite", "BG_shuzikuang.png")
	self.m_editBox = CCEditBox:create(editSize, editpic)
    self.m_editBox:setMaxLength(20)
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	self.m_editBox:setFontColor(cc.c3b(0, 0, 0))
	self.m_editBox:setAnchorPoint(cc.p(0, 0))
	self.m_editBox:setPosition(ccp(0, 0))
	--105214=在此输入昵称
    self.m_editBox:setPlaceHolder(getLang("105214"))
    self.ui.m_searchNode:addChild(self.m_editBox)

     local myAllianceId = PlayerInfoController:getAllianceId()
     if myAllianceId == "" then
       return
    end
     FestivalActAllianceMemberCmd.create(myAllianceId,function( tbl )
     	-- body
     	self:refreshUI(tbl.list)
        dump(tbl,"FestivalActAllianceMemberCmd--------")
     end)

	return true
end

function FestivalActSearchPlayerView:refreshUI( data )
   
	if data and #data > 0 then
        local playerData = {}
        local j = 0
		for i,v in ipairs(data) do
			if v.uid ~= PlayerInfoController:getUid() then
				
                local index = math.floor(j/3 + 1)
                j = j + 1
				if not playerData[index] then
					playerData[index]  = {}
				
				end
				table.insert(playerData[index],v)
		    end
		end
		self.ui:setTableViewDataSource("m_tableview", playerData)
     end
	
end


function FestivalActSearchPlayerView:onSearchClick( ... )	

   if self.m_editBox:getText() =="" then
		LuaController:flyHint("","",getLang("681487"))
	    return
   end
   self.ui.m_searchBtn:setEnabled(false)
   FestivalActSearchPlayerCmd.create(self.m_editBox:getText(),1,false,function ( tbl )
   	   self.ui.m_searchBtn:setEnabled(true)
       dump(tbl,"FestivalActSearchPlayerCmd--------")
       self:refreshUI(tbl.list)
   end)
  
end

function FestivalActSearchPlayerView:parseSearchPlayer( data )
	-- body
	
end

function FestivalActSearchPlayerView:onBackClick( ... )
	-- body
	 PopupViewController:call("removePopupView", self)
end


function FestivalActSearchPlayerView:onEnter( )
	 registerScriptObserver(self,self.onBackClick, "FestivalActSearchPlayerCell_touch")
end

function FestivalActSearchPlayerView:onExit( )
     unregisterScriptObserver(self, "FestivalActSearchPlayerCell_touch")
end

return FestivalActSearchPlayerView