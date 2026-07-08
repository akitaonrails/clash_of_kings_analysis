
local Utils = Drequire('game.formationTrain.utils.Utils')

local AbyssWarRankView = class("AbyssWarRankView", function( )
	return PopupBaseView:create()
end)




 local  AbyssWarRankCell = class("AbyssWarRankCell", cc.Layer)

function AbyssWarRankView:create()

	
    local view = AbyssWarRankView.new()
    Drequire("game.AbyssWar.AbyssWarRankView_ui"):create(view,0)
	if view:initView() == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function AbyssWarRankView:ctor()
  
 
end

function AbyssWarRankView:onBackCommon()
	self:call("closeSelf")
end 
--miniMap
function AbyssWarRankView:initView()
    
	local view_size = self:getContentSize()
    local bg_size   = self.ui.m_viewBg_bk:getContentSize()
    self.ui.m_viewBg_bk:setScaleX(view_size.width / bg_size.width)
    self.ui.m_viewBg_bk:setScaleY(view_size.height / bg_size.height)

	self.m_rankData = {}
	self.m_gridView = Utils.createMultiColTableView({parent = self.ui.m_nodeGrid, owner = self})
    
	 self.ui.m_titleTxt:setString(getLang("52793109"))

	self.type = "local" --默认为本服
    return true
end

function AbyssWarRankView:updateRank(data)
	self.m_rankData = data.rankOneInfo or {}

	table.sort(self.m_rankData, function(a, b)
        return tonumber(a.level_group) < tonumber(b.level_group)
    end)
	self.m_gridView:reloadData()
end
function AbyssWarRankView:onEnter()
	--UIComponent:call("showPopupView",1)
	gNotifierCenter:listen("AbyssWar.all_rankInfo", self.updateRank, self)
	--AbyssWarController:reqGetAllRank(self.type)
	self:onTypeBtn1Click()
end 

function AbyssWarRankView:onExit()
	gNotifierCenter:ignore("AbyssWar.all_rankInfo", self.updateRank, self)
end 

function AbyssWarRankView:onTypeBtn1Click()
 

    self.ui.m_pTypeBtn1:setEnabled(false)
    self.ui.m_pTypeBtn2:setEnabled(true)
    
	self.ui.m_pLabelRank1:setColor(cc.c3b(251, 235, 187))
	self.ui.m_pLabelRank2:setColor(cc.c3b(166, 171, 176))
	self.type = "local"
	AbyssWarController:reqGetAllRank(self.type)
end

function AbyssWarRankView:onTypeBtn2Click()
    cclog("kpiCenterMainView:onTypeBtn2Click")

    self.ui.m_pTypeBtn1:setEnabled(true)
    self.ui.m_pTypeBtn2:setEnabled(false)
    self.type = "group"
	AbyssWarController:reqGetAllRank(self.type)
	self.ui.m_pLabelRank2:setColor(cc.c3b(251, 235, 187))
	self.ui.m_pLabelRank1:setColor(cc.c3b(166, 171, 176))
   
end

function AbyssWarRankView:gridAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx>#self.m_rankData then
		return
	end
	local cell = tab:dequeueGrid()
  
	--  self.areaId = params.areaId or 0
    -- self.type = params.type or 0
	local callback = function(level_group)
	   local view = Drequire('game.AbyssWar.AbyssWarRankSubView'):create({areaId = level_group,type = self.type})
     	PopupViewController:addPopupView(view)
	end

	if not cell then
		cell = AbyssWarRankCell:create(callback) 
	end
	cell:refreshCell(self.m_rankData[dataIdx],self.type)
	return cell
end

function AbyssWarRankView:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_rankData / 2)
end

function AbyssWarRankView:numberOfGridsInCell(tab)
	return 2
end


function AbyssWarRankView:gridSizeForTable(tab, idx)
	return 315 , 368
end

function AbyssWarRankCell:create(callback)
    local view = AbyssWarRankCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarRankCell.ccbi",0,nil,true,nil)

    if  view:initView(callback) then  return view end 
end 

function AbyssWarRankCell:initView(callback) 

	self.callback = callback
    
    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	self.touchLayer = cc.Layer:create()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    self:addChild(self.touchLayer)

    return true
end 

function AbyssWarRankCell:onEnter()
end 

function AbyssWarRankCell:onExit()
end 

function AbyssWarRankCell:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)

	return true
end

function AbyssWarRankCell:onTouchEnded( x, y )
	dump("touch end+++")
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end

	if isTouchInside(self.ui.m_touchNode, x, y) == false then
		return
	end
    
	if self.parmas.u_info == nil then
		LuaController:flyHint("", "", getLang("52793135")) 
	--	CCCommonUtilsForLua:call("flyHint", getLang("52793135"))
		return
	end
	if self.callback then
		self.callback(self.parmas.level_group)
	end
end


function AbyssWarRankCell:refreshCell(parmas,type)
 	
	self.parmas = parmas
	
	self.ui.m_pLabelRankName:setString(self:getRankName(self.parmas.level_group))
	Dprint(parmas)
	
	if self.parmas.u_info  then
		self:createHead(self.parmas.u_info)
       
		local  firstNem =  type == "local"  and self.parmas.u_info.abbr or self.parmas.u_info.sid
		
		if firstNem ~= "" then 
			
			self.ui.m_pLabelName:setString( string.format("[%s] %s", firstNem, self.parmas.u_info.name))
		else 
			self.ui.m_pLabelName:setString( self.parmas.u_info.name)
		end 
	else 
		self:createNoHead()
		self.ui.m_pLabelName:setString(getLang("138130"))
	end
end 

function AbyssWarRankCell:createNoHead()
	 self.ui.m_pNodeHead:removeAllChildren()
     
	local bg1 =  CCLoadSprite:createSprite("AbyssWar_touxxiangdi.png")
     self.ui.m_pNodeHead:addChild(bg1)

	local head = CCLoadSprite:call("createSprite", "g044.png")
	CCCommonUtilsForLua:call("setSpriteMaxSize", head, 95, true)
	 self.ui.m_pNodeHead:addChild(head)
	self.ui.m_pNodeHead:setScale(0.9)
end 
function AbyssWarRankCell:createHead(u_info)
     --头像
    local u_info = u_info
    self.ui.m_pNodeHead:removeAllChildren()

	 local bg1 =  CCLoadSprite:createSprite("AbyssWar_touxxiangdi.png")
     self.ui.m_pNodeHead:addChild(bg1)

    local pic = u_info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    --local head = CCLoadSprite:call("createSprite", pic)

    --CCCommonUtilsForLua:call("setSpriteMaxSize", head, 95, true)
   
    local picVer = tonumber(u_info.picVer or 0)
    local uid = u_info.uid
    --local m_headImgNode = HFHeadImgNode:call("create")

	local head = CCCommonUtilsForLua:call("makeUserHeadIcon",uid, pic, tonumber(u_info.picfraId),picVer, 95)
	self.ui.m_pNodeHead:addChild(head)
    -- if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
    --     m_headImgNode:call(
    --         "initHeadImgUrl2",
    --         self.ui.m_pNodeHead,
    --         CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer),
    --         1.0,
    --         95,
    --         true
    --     )
   -- end
    
	self.ui.m_pNodeHead:setScale(0.8)
end
function AbyssWarRankCell:getRankName(level_group)
   if level_group == "0" then
        return getLang("52793087")
    end
	local area = AbyssWarController:getInstance():getAreaInfo(level_group)
	if area then
		return getLang(area.name)
	end
	return level_group
end 
return AbyssWarRankView