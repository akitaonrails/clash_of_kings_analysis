

local AbyssWarBattleFailure = class("AbyssWarBattleFailure", function( )
	return PopupBaseView:create()
end)


local AbyssWarJumpCell = class("AbyssWarJumpCell",cc.Layer)

function AbyssWarBattleFailure:create(params)

	
    local view = AbyssWarBattleFailure.new()
    Drequire("game.AbyssWar.AbyssWarBattleFailure_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function AbyssWarBattleFailure:openCountdown()

   
    self:closeCountdown()
  
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
    self:updateTime(dt)
           end, 1, false))
end 

function AbyssWarBattleFailure:closeCountdown()
     if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
   
end 

function AbyssWarBattleFailure:ctor()
  
 
end



--miniMap
function AbyssWarBattleFailure:initView(params)
       
        CCLoadSprite:call("doResourceByCommonIndex", 502, true)
		CCLoadSprite:call("doResourceByCommonIndex", 101, true)
		CCLoadSprite:call("loadDynamicResourceByName", "goods")
		CCLoadSprite:call("loadDynamicResourceByName", "DailyActive_face")
      CCLoadSprite:call("loadDynamicResourceByName", "StrongestLord2025_face")
      CCLoadSprite:call("loadDynamicResourceByName", "StrongestLord2025_face2")

	local spine = self:createAnimation("sk_trade_result.atlas", "sk_trade_result.json")
    if spine then
		self.ui.m_nodeSpine2:addChild(spine)
        spine:setAnimation(0, "ani2_defeat", true)
    end
	
	 local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    
    local jumpConfig = AbyssWarController:getInstance():getAbyssWarModle():getAbyssWarJumpConfig()
    local id =  AbyssWarController:getInstance():getAreaInfo().id
    self.jumpArray = jumpConfig[id] or {}

    self.ui.m_pMarquee3:setString(getLang("52793127"))--52793129=战斗失败
    self.ui.m_pLabelTips:setString(getLang("52793126"))--52793128=您的军队在战斗中被击败了
    self:initTableView()

    self.ui.m_btnAgain:setTouchEnabled(tonumber(params.failure_times or 0) > 0)
    
    if tonumber(params.failure_times) > 0 then
         self.ui.m_pLabelNum:setString(getLang("2910520")..params.failure_times)
    else
        -- body
         self.tagTime = tonumber(params.failure_flush or 0) /1000
         self:openCountdown()
    end
    return true
end


---活动倒计时
function AbyssWarBattleFailure:updateTime(dt)
 
   
   if not  self.tagTime then return end
	 local leftTime =  self.tagTime -  getTimeStamp()
	if leftTime > 0 then
        self.ui.m_pLabelNum:setString(getLang("52793117")..CC_SECTOA(leftTime))
	else

        self.ui.m_pLabelNum:setString(getLang("52793117")..CC_SECTOA(leftTime))
         self:closeCountdown()
        -- body
	end
 
end 

function AbyssWarBattleFailure:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function AbyssWarBattleFailure:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function AbyssWarBattleFailure:onCloseBtnClick(  )
	self:call("closeSelf")
    AbyssWarController:getInstance():updateFightData()
    PopupViewController:call('removeLastPopupView')
    --  gNotifierCenter:trigger("AbyssWar_CallBackUpdate")
end
function AbyssWarBattleFailure:onAgainBtnClick()
    self:call('closeSelf')
    PopupViewController:call('removeLastPopupView')
    AbyssWarController:getInstance():updateFightData()
    AbyssWarController:getInstance():requestFight()
end 

function AbyssWarBattleFailure:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

function AbyssWarBattleFailure:onEnter()
end 

function AbyssWarBattleFailure:onExit()
     self:closeCountdown()
end 


function AbyssWarBattleFailure:initTableView()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function AbyssWarBattleFailure:cellSizeForTable(tab, idx)

	return 520,105
end 
function AbyssWarBattleFailure:numberOfCellsInTableView(tab)
	return #self.jumpArray
end 
function AbyssWarBattleFailure:tableCellAtIndex(tab, idx)

	if idx >= #self.jumpArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.jumpArray[luaIndex]

	local cell = tab:dequeueCell()


    --CCCommonUtilsForLua.jumpToTarget(info.gotype,info.go)
     
    local callback = function(info)
        PopupViewController:call("removeAllPopupView")
        CCCommonUtilsForLua.jumpToTarget(info.gotype,info.go)
    end
    
	if not cell then
		cell = AbyssWarJumpCell:create(callback) --默认为0
	end

	cell:refreshCell(itemData)

	return cell

end 

function AbyssWarJumpCell:create(callback)
	  
    local view = AbyssWarJumpCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarJumpCell.ccbi",0,nil,true,{"onButtonGo"})
	if view:initView(callback) then
		return  view
	end 
	
	return nil 
end  

function AbyssWarJumpCell:initView(callback)
   
    self.callback = callback
	
	return true 
end 

function AbyssWarJumpCell:onButtonGo(  )

    if self.callback then
        self.callback(self.jumpData)
    end
end

function AbyssWarJumpCell:refreshCell(params)
     
    self.jumpData = params
    self.ui.m_pLabelName:setString(getLang(params.name))
    
    self.ui.m_pNodeIcon:removeAllChildren()
    
    local icon = CCLoadSprite:call("createSprite", params.icon..".png")
    CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 84, true)
    self.ui.m_pNodeIcon:addChild(icon)

    Dprint(params)
	
end 



return AbyssWarBattleFailure