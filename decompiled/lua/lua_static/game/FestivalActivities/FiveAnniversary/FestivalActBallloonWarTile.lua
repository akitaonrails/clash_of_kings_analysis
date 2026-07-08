FestivalActBallloonWarTile = class("FestivalActBallloonWarTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

function FestivalActBallloonWarTile:create( index )
     
    if CCCommonUtilsForLua:isFunOpenByKey("five_balloon") then
        if isCrossServerNow() then
             CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
             return nil
        end
        local tile = FestivalActBallloonWarTile.new(index)
        
        if tile:initView(index) then
            
            return tile
        end
    else
       
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("152622"))

    end
    return nil
end

function FestivalActBallloonWarTile:ctor(index)
    self.cityIndex = index
    self.controller =  require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance()
    self.controller:reqData("57427")
end

function FestivalActBallloonWarTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:refreshView()

    return true
end

function FestivalActBallloonWarTile:refreshView()
    if self.cityInfo == nil then
        return
    end
    self:call("setButtonCount", 2)
    self:call("setButtonName", 2, _lang("102271"))
    self:call("setButtonState", 2, TileButtonState.ButtonInformation)
    local function callback() self:clickDetail() end
    self:call("setButtonCallback", 2, cc.CallFunc:create(callback))

    self:call("setButtonName", 3, _lang("139082"))
    self:call("setButtonState", 3, TileButtonState.ButtonRally)
    local function callback() self:clickMove() end
    self:call("setButtonCallback", 3, cc.CallFunc:create(callback))

    self.moveBtn = self:call("getButton", 3)
    self.moveBtn:setEnabled(false)

    local moveNode = self:call("getBtnNode", 3)
    if  self.moveBtn== nil or moveNode == nil then
        return
    end

    self.m_lbTime = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    self.m_lbTime:setColor(cc.c3b(242, 237, 222))
    self.m_lbTime:setAnchorPoint(cc.p(0.5, 0.5))
    moveNode:addChild(self.m_lbTime)
    self.m_lbTime:setPosition(cc.p(0,-20))
      


    
end

function FestivalActBallloonWarTile:refreshState()
   self.moveBtn:setEnabled( self.controller.moveCD <= 0)



     if self.entry1 then
      self:getScheduler():unscheduleScriptEntry(self.entry1)
      self.entry1 = nil
     end

    if self.controller.moveCD >0 then
        
        
         self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
         self:onUpdateTime(dt)
           end, 1, false))
          self:onUpdateTime(0)
    end
   
end



function FestivalActBallloonWarTile:onUpdateTime(dt)
    if   self.controller.moveCD > 0 then
         self.controller.moveCD =   self.controller.moveCD - dt
         
         self.m_lbTime:setString(CC_SECTOA( self.controller.moveCD))       
        
         
    else
          self.controller.moveCD = 0
         self:getScheduler():unscheduleScriptEntry(self.entry1)
         self.entry1 = nil

          self.m_lbTime:setString("")         
          self.moveBtn:setEnabled(true)

    end
end







function FestivalActBallloonWarTile:clickDetail()

     local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross == -1 then

        local festivalId = require("game.FestivalActivities.FestivalActivitiesController").getInstance():getOpenFestivalId()
        if festivalId ~= "" then
          require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(festivalId)

        end 
        
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
    self:closeTile()

    
end
function FestivalActBallloonWarTile:onEnter()
    registerScriptObserver(self, self.refreshState, "FestivalActBalloonWarNode_refresh")
end
function FestivalActBallloonWarTile:onExit( ... )
   

    unregisterScriptObserver(self, "FestivalActBalloonWarNode_refresh")
     if self.entry1 then
      self:getScheduler():unscheduleScriptEntry(self.entry1)
      self.entry1 = nil
     end
    
end
function FestivalActBallloonWarTile:clickMove( ... )
   

    ---是否在CD时间内
    local controller =  require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance()
    if controller.moveCD > 0 then
        
       return
    end

     require("game.FestivalActivities.FiveAnniversary.FestivalActBalloonWarNodeCtr").getInstance():reqMoveCmd("57427")
end

function FestivalActBallloonWarTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")  
    self:call("closeThis")
end
