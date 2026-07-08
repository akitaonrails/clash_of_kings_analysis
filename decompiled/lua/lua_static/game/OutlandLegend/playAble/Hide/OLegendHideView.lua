
local OLegendHideView = class("OLegendHideView", cc.Layer)
local OLegendHideProCell  = class("OLegendHideProCell",cc.Layer)

local OL_HideController =require("game.OutlandLegend.playAble.Hide.OLegendHideController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()

local hideConfig  =  OL_PlayAbleController:getPlayAbleModle():getOLegendHideSeekConfig()

function OLegendHideView:create()

    CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Hide_face")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")
    local view = OLegendHideView.new()
    Drequire("game.OutlandLegend.playAble.Hide.OLegendHideView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function OLegendHideView:ctor()
    

end


function OLegendHideView:initView()
    
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width,420))
    
    self.proNode = {}
    self:updateView()
     
    self.ui.m_pNodeAndroid:setVisible(isAndroid())
 
    
    return true
end


function OLegendHideView:getViewContentSize()
    return self:getContentSize()
end 


function OLegendHideView:updateView()
     self:updateLoseNumView()
     self:updateProView()
end 

function OLegendHideView:updateProView()
    
    for index = 1,#OL_HideController.hideSeekData do 
        local proData = OL_HideController.hideSeekData[index]
        if not self.proNode[proData.pointId] then 
            local pro = OLegendHideProCell:create(proData,OL_HideController.currLevelId)
            self.proNode[proData.pointId] = pro
            pro:setPosition(ccp(-320,-30))
            self.ui["m_pNodePro"..index]:addChild(pro)
        else 
            self.proNode[proData.pointId]:refreshCell(proData)
        end 
    
    end 
end 
function OLegendHideView:updateLoseNumView()
    


    for index = 1,3 do 
        local name =  index  <= OL_HideController.failures and "zhigaocheng_zhuomiceng_icon_01.png" or "zhigaocheng_zhuomiceng_icon_04.png"
        local sf =  CCLoadSprite:call("getSF", name)
        self.ui["m_pSpriteNum"..index]:setSpriteFrame(sf)
    end 
end 

function OLegendHideView:onControlButtonInfo()
     -- 说明
    --681820=说明 52903131=捉迷藏的帮助内容占位
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52903131"),{title = getLang("681820")})
	PopupViewController:addPopupView(view)
end 

function OLegendHideView:fightEnd() --需要检测掉落
end 
function OLegendHideView:onEnter()
    
     gNotifierCenter:listen("push.outland.hideSeek", self.updateView, self)
     gNotifierCenter:listen("outlandLegend_updateEquipment",self.updateView,self)
     --OL_HideController:requestUpdateByTimeOver()
end 

function OLegendHideView:onExit()

     gNotifierCenter:ignore("push.outland.hideSeek", self.updateView, self)
     gNotifierCenter:ignore("outlandLegend_updateEquipment",self.updateView,self)
    -- gNotifierCenter:ignore("outlandLegend_fightEnd", self.fightEnd, self)
end 

function OLegendHideView:openGhostsUpgradeView(type)

    local view =  Drequire("game.OutlandLegend.playAble.Ghosts.OLegendGhostsUpgradeView"):create({selectId = type})
	PopupViewController:addPopupView(view)

end 


---------------------OLegendHideProCell-----------------------

function OLegendHideProCell:create(params,currPoint)
	  
    local view = OLegendHideProCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendHideProCell.ccbi",0,nil,true, {"onButtonGo"})
	if view:initView(params,currPoint) then
		return  view
	end 
	
	return nil 
end  



function OLegendHideProCell:onButtonGo()

    local nowtime = getTimeStamp()
    local ds =self.cdTime /1000  - nowtime
    if ds <= 0   then

        local pointData = OL_MapController:getMapPointInfo(self.mPointId)
        if  pointData.status == OL_MapController.MPointState.LOCKED then 
           
            LuaController:flyHint("", "", getLang("52903561"))  
        else
            -- body
            OL_HideController.currLevelId = self.mPointId
            gNotifierCenter:trigger("outlandLegend_force_change_point", {mPointId = self.mPointId})
        end 

      
    else 
        LuaController:flyHint("", "",getLang("52903560",format_time(ds)))         
    end 
    
	
end 

function OLegendHideProCell:initView(params,currPoint)
    
    self.mPointId = params.pointId
    self.mCurrPointId = currPoint
    self.config = params
    
    self.isCurrPoint = self.mPointId == currPoint
    self.ui.m_pSpriteNumBg2:setVisible(self.isCurrPoint)
    self.ui.m_pSpriteNumBg1:setVisible(not self.isCurrPoint)
   
    self.ui.m_barCurr:setVisible(self.isCurrPoint)
    self.ui.m_barOther:setVisible(not self.isCurrPoint)
   
    self.ui.m_barCurr1:setVisible(self.isCurrPoint)
    self.ui.m_barOther1:setVisible(not self.isCurrPoint)

    self.bar = self.isCurrPoint and self.ui.m_barCurr or self.ui.m_barOther

    self.ui.m_pLabelTTF8:setString(params.threshold)    

    self.ui.m_pNodePointImg:removeAllChildren()

    if  self.isCurrPoint then 
        self.icon = CCLoadSprite:createSprite("zhigaocheng_zhuomiceng_icon_03.png")
        self.icon:setPositionY(-6)
        self.ui.m_pNodePointImg:addChild(self.icon)
      
    else 
        local pointData = OL_MapController:getMapPointInfo( self.mPointId)

        if pointData then 
            self.icon = CCLoadSprite:createSprite(pointData.baseData.area_icon..".png")
            self.icon:setScale(0.18)
            self.ui.m_pNodePointImg:addChild(self.icon)
        end 
    end 
    
    self:initSign()
    self:initSpine()
    self:refreshCell(params)
	return true 
end 

function OLegendHideProCell:initSpine()
    local function getSpine(name,action)
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local json = rootPath ..name..".json"
        local atlas = rootPath ..name..".atlas"
    
        if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
            local animationObj = IFSkeletonAnimation:call("create", json, atlas)
            if animationObj then
                animationObj:setAnimation(0,action, true)
                return  animationObj
            end    
        end 
         return nil 
    end

    self.sign = getSpine("sk_oLegendHide_sign",self.isCurrPoint and "ani2_hong" or "ani1_lan" )

    if self.sign then 
        self.ui.m_pNodeSpine:addChild(self.sign)
    end 
end 
function OLegendHideProCell:initSign()
   
    for index = 1,#hideConfig.scores_sign do
        local num = hideConfig.scores_sign[index]
        local posX =  num * 480 /hideConfig.scores_max
        self.ui["m_pSpriteSign"..index]:setPositionX(posX)
    end 
  
end 
--刷新头像
function OLegendHideProCell:refeshEnemyHead(proNum)
     
    local str = self:getViewHeads()
    
    self.ui.m_pNodeHead:removeAllChildren()

    local function getEnemyIcon(enemyId)

        local data =   OL_BattleController:getBattleModle():getOLBattleEnemyInfo(enemyId)
        local node = cc.Node:create()
        
        local bg =  CCLoadSprite:call("createSprite","ui_oLegend_kuang_m.png")
        node:addChild(bg)
        
        local icon =  CCLoadSprite:call("createSprite",data.icon..".png")
       
        local btn = cc.ControlButton:create("", "Helvetica", 18)
        local iconSize = icon:getContentSize() or cc.size(101, 101)
        btn:setPreferredSize(iconSize)
        btn:setAnchorPoint(cc.p(0.5, 0.5))
        local function onClick()
            OL_Controller:openMonsterDetailView(enemyId)
        end
        btn:addHandleOfControlEvent(onClick, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

        node:addChild(btn)
        node:addChild(icon)

        node:setScale(0.3)
        return node 
    end

    if str ~= "" then 
        local arr  =  string.split(str,"|")
        for index = #arr,1,-1 do 
             local  scores = hideConfig.scores[(#arr - index) + 1]
             local  data = arr[index]
             if data ~= "0" and data ~= ""  then 

                if proNum >= tonumber(scores.min) then 
                    local head = getEnemyIcon(data)
                    local posx = (scores.min +  (scores.max - scores.min)/2)  * 480 / hideConfig.scores_max
                    head:setPositionX(posx)
                    head:setPositionY(27)
                    self.ui.m_pNodeHead:addChild(head)
                end  
               
             end  
        end 
    end 
    
end 
-- function OLegendHideProCell:updateHeadByPro()
--     local pro = self.config.
-- end 

function OLegendHideProCell:getViewHeads()
    local arr =  OL_HideController.monsterInfo[self.mPointId]
    local itemId =   OL_BattleController:getEquipedItemId(OLegendItemController.BagType.Intelligence)

    itemId = (itemId == "") and "0" or itemId
    local data = {}
    for _, v in pairs(arr) do 
        if v.intelligenceGoods == itemId then 
            return v.monsterList
        end 
    end 
    
    for _, v in pairs(arr) do 
        if v.intelligenceGoods == "0" then 
            return v.monsterList
        end 
    end 
    return ""
end 
function OLegendHideProCell:refreshCell(params)
     
    self.ui.m_pLabelTTF8:setString(params.threshold)

    self.config = params

    self.cdTime = params.cdTime 


    local nowTime =  getTimeStamp() 
    local ds = self.cdTime/1000  - nowTime 

    if not self.isCurrPoint then 
        local pointData = OL_MapController:getMapPointInfo(self.mPointId)
        

        CCCommonUtilsForLua:call("setSpriteGray",self.icon,pointData.status == OL_MapController.MPointState.LOCKED or ds > 0 )--蛋糕置灰
        self.ui.m_pSpritelock:setVisible(ds > 0)
      --  self.ui.m_pControlGo:setEnabled(pointData.status == OL_MapController.MPointState.UNLOCKED and  params.cdTime == 0 ) 
    else 
        self.ui.m_pControlGo:setEnabled(false)
        self.ui.m_pSpritelock:setVisible(false)
    end     
    
  
   
    local scale = params.threshold  / hideConfig.scores_max
    
    if self.sign then 
        local pox = 470.0 * scale
        local offest = self.isCurrPoint and 30 or -30
        pox = pox + offest
        self.sign:setPositionX(pox)
    end 
   
    self.bar:setScaleX(scale)

    self:closeSchedule()
   
    self.ui.m_pLabelTTF23:setVisible(ds > 0)
    if ds > 0 then 
      
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self:updateTime()
    end 

    self:refeshEnemyHead(params.threshold)
end 


function OLegendHideProCell:updateTime(dt)
    local nowTime =  getTimeStamp() 
    local ds = (self.cdTime/1000  - nowTime ) 
    if ds >= 0 then 
     	self.ui.m_pLabelTTF23:setString(format_time(ds))
    else 
        self:closeSchedule()
        self.ui.m_pLabelTTF23:setVisible(false)
        OL_HideController:requestUpdateByTimeOver()
         
    end 
 end 

function OLegendHideProCell:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end


function OLegendHideProCell:onEnter()

end 

function OLegendHideProCell:onExit()
   self:closeSchedule()
end 


return OLegendHideView