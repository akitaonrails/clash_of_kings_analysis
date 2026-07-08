
----------------
--宝藏Boss 攻击 界面
----------------
local DHBossEnemyNode = class("DHBossEnemyNode", PopupBaseView)

local DHBossController =  require("game.activity.DunHuangBoss.DHBossController")
local default_ccb_ui = "game.activity.DunHuangBoss.DHBossEnemyNode_ui"

function DHBossEnemyNode:create(viewSize)

	local node = DHBossEnemyNode.new(viewSize)
	if node:initNode() then return node end
end

function DHBossEnemyNode:ctor(viewSize)
    Drequire(default_ccb_ui):create(self,5,viewSize)
	CCLoadSprite:call("loadDynamicResourceByName","BossAttack_face")
    self.controller = require("game.activity.DunHuangBoss.DHBossController").getInstance()
	self:initBase()
end



function DHBossEnemyNode:create(actId, ccb_ui)
	local node = DHBossEnemyNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function DHBossEnemyNode:initNode( )
	return true
end

function DHBossEnemyNode:initBase()

    self.dataConfig = self.controller:compareCamp(DHBossController.CampType.CampA) and DHBossController.DHBossCamp2 or DHBossController.DHBossCamp1
	self:setBossBaseInfo()

	for i=1,3 do --转型
        tolua.cast(self.ui["m_clipBlood"..i], "cc.ClippingRectangleNode")
    end
	
    self:initBossSpine()

    self:updateBoxText()
    self:refreshUI()
    self:initBossDes()
    
    if self:disTimer() then 
        self.ui.m_btnCamp:setEnabled(false)
    else 
        self.ui.m_btnCamp:setEnabled(true)
    end 
    
end


function DHBossEnemyNode:onPopupReturnClick()
    PopupViewController:call("removePopupView", self)
end

function DHBossEnemyNode:updateBoxText()
    -- body
        local leftNum =(tonumber(self.controller.bossdata.dailyRewardCount) and tonumber(self.controller.bossdata.dailyRewardCount) > 0) and tonumber(self.controller.bossdata.dailyRewardCount) or 0
        local textFomat1 = "<s 20><c 742d04ff>"
        local textFomat2 = "<c 4c721fff>"
        --今©∫日还可获得{0}次奖励
        local text = textFomat1..getLang("52571022",textFomat2..leftNum..textFomat1)
        local tempLb = cc.Label:createWithSystemFont(getLang("52571022",leftNum), "Helvetica", 20)
        local width = tempLb:getContentSize().width
        width = width > 450 and 450 or width +10
        local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
        self.ui.m_nodeBoxDesc:removeAllChildren()
        self.ui.m_nodeBoxDesc:addChild(contentLabel)
        self.ui.m_nodeBoxDesc:setPositionX(-width/2 -60)


        local sdayAttackResume = string.split(self.controller.bossdata.dayAttackResumeTimes,";")

     --   self.ui.m_lbMarch:setString(getLang("52527234",unpack(sdayAttackResume)))
         self.ui.m_lbMarch:setString(getLang("52571020",sdayAttackResume[1],sdayAttackResume[2]))
     
         local text = tonumber(self.controller.bossdata.useAtkNum)  .."/".. tonumber(self.controller.bossdata.sumAtkNum)
         self.ui.m_lbBtnMarch:setString(text)

        

end
function DHBossEnemyNode:refreshUI()   
  
     local curhp = 0
     local maxhp = 0
    if self.controller:compareCamp(DHBossController.CampType.CampA)  then
      
        curhp = tonumber(self.controller.bossdata.bCurHP) 
        maxhp = tonumber(self.controller.bossdata.bMaxHP) 

    elseif self.controller:compareCamp(DHBossController.CampType.CampB)  then
       
        curhp = tonumber(self.controller.bossdata.aCurHP) 
        maxhp = tonumber(self.controller.bossdata.aMaxHP) 
    end
     
     
    if tonumber(self.controller.bossdata.useAtkNum)  == 0  or curhp == 0 then
        -- body
         self.ui.m_marchBtn:setEnabled(false)
    else 
         self.ui.m_marchBtn:setEnabled(true)
    end
    
	self:refreshBloodBar(curhp,maxhp)

end


function DHBossEnemyNode:setBossBaseInfo()
	-- body
    --self.ui.m_pLabelRnaKTittle:setString(getLang("103843"))
    self.ui.m_pLabelATKRank:setString(getLang("52571013",self.controller:getRealNum(self.controller.bossdata.killRank))) -- 进攻排名
	self.ui.m_pLabelHelpRank:setString(getLang("52571014",self.controller:getRealNum(self.controller.bossdata.donateRank))) --援助排名
	self.ui.m_pLabelATKIntegral:setString(getLang("52571015",self.controller:getRealNum(self.controller.bossdata.killScore))) --进攻积分
	self.ui.m_pLabelHelpIntegral:setString(getLang("52571016",self.controller:getRealNum(self.controller.bossdata.donateScore))) --援助积分
end


function DHBossEnemyNode:refreshBloodBar(curBlood,maxBlood)
     
    curBlood = curBlood and curBlood or 0
    maxBlood = maxBlood and maxBlood or 0
  
    local rect = self.ui.m_clipBlood1:getClippingRegion()
    rect.width = 460 * (curBlood/maxBlood)
    self.ui.m_clipBlood1:setClippingRegion(rect)  
    local perStr = string.format("%.2f", curBlood/maxBlood*100)
    self.ui.m_lbBlood:setString(perStr.."%")
    self.ui.m_clipBlood1:setVisible(true)
end


function DHBossEnemyNode:initBossSpine()
     
	local  dataString = self.controller:getDataBase(self.dataConfig,"k1")
	local  spineNameArray = string.split(dataString,"|")
    local  bossASpine = nil 
    local  fileName =    spineNameArray[1]
    local  jsonName = spineNameArray[2]

    if fileName and  jsonName then
        -- body
        bossASpine =  self.controller:createAnimation(fileName,jsonName)
    end
    
    if bossASpine then
        -- body
        bossASpine:setAnimation(0, "dj", true)
        self.ui.m_pNodeSpine:addChild(bossASpine)
    end

end 


function DHBossEnemyNode:disTimer()  --计时器
    

    if not  self.controller.bossdata.endChooseTime then
        -- body
        self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    
        local startTime, endTime = self.festivalCtl:getActivityStartAndEndTime(self.controller.activityId)
        local disTime = endTime -  getWorldTime()
    
        return disTime < 24*60*60  --小于24小时
    else
        
        local  endTime =  tonumber(self.controller.bossdata.endChooseTime)/1000
        return endTime < getWorldTime()  --小于24小时
    end

    return true
        -- body
end


function DHBossEnemyNode:initBossDes()

	local  des = self.controller:getDataBase(self.dataConfig,"k4")
    self.ui.m_lbDesc:setString(getLang(des))

    local bossName = self.controller:getDataBase(self.dataConfig,"k2")
    self.ui.m_lb1:setString(getLang(bossName))
end 


function DHBossEnemyNode:onEnter()
--	registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function DHBossEnemyNode:onExit()

   
	--unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	--self:closeSchedule()
end

function DHBossEnemyNode:onClickToFriendly() --去捐赠ui
    
    local camp =  self.controller:compareCamp(DHBossController.CampType.CampA) and DHBossController.CampType.CampA or DHBossController.CampType.CampB
    self.controller:jumpWorldBossTypeFormCamp(nil,camp)
    
    local view = self.controller:getCampView(DHBossController.CampViewType.FriendlyNode)
	PopupViewController:addPopupInView(view) 
	PopupViewController:call("removePopupView", self)
end

function DHBossEnemyNode:onClickCamp() --转换阵营
    
    if self:disTimer() then 
        self.ui.m_btnCamp:setEnabled(false)
        return 
    end 

    local view = Drequire("game.activity.DunHuangBoss.DHBossSelectConfirmNode"):create()

   
    view:setCkilckFun(function()
        local changeCamp = -1
        if self.controller:compareCamp(DHBossController.CampType.CampA)  then
             changeCamp =  DHBossController.CampType.CampB
        elseif self.controller:compareCamp(DHBossController.CampType.CampB) then
             changeCamp =  DHBossController.CampType.CampA
        end
 
         self.controller:sendDHBossChose(changeCamp,function ()
         self.controller:sendDHBossData(true)
         PopupViewController:call("removePopupView", self)
       end)
     end,nil)
	PopupViewController:addPopupView(view) 

end


function DHBossEnemyNode:onControlRank() --点击排行榜
	
    loadCommonResource(3, true)
	local view =  self.controller:getCampView(DHBossController.CampViewType.RankNode)
    --Drequire("game.activity.DunHuangBoss.DHBossRankNode"):create()

    PopupViewController:addPopupInView(view)
end



function DHBossEnemyNode:onClickBoxBtn()
    local rewardId = self.controller.bossdata.dayAtkReward
    Dprint("rewardId = ",rewardId)
    local  reward = arrayToLuaTable(GlobalData:call("getCachedRewardData", rewardId))
    if  table.isNilOrEmpty(reward) then
        GlobalData:call("shared"):call("requestRewardData", rewardId)
    end
    local view = Drequire("commonView.RewardListShowView"):create({
        rewardId = rewardId, 
        reward= reward,
    })
    PopupViewController:call("addPopupView", view)
end 

function DHBossEnemyNode:onClickHelp()
    local  des  = self.controller:getDataBase(self.dataConfig ,"k8")
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(des))
	PopupViewController:addPopupView(view)
end


function DHBossEnemyNode:onClickMarchBtn() --点击出征按钮
	

    if self.controller:isTimeOver() then
        -- body
        self.ui.m_marchBtn:setEnabled(false)
        return 
    end 
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")  
    for k, v in pairs(marchInfo) do       
        if v:getProperty("ownerType") == PlayerType.PlayerSelf  and  v:getProperty("marchType") == MarchMethodType.WORLD_HDBOSS_CAMP then                 
            CCCommonUtilsForLua:call('flyHint', '', '', getLang('670706'))
            return
        end        
    end
    
    local point  = 0

    if self.controller:compareCamp(DHBossController.CampType.CampA)  then
        -- body
        point =  tonumber(self.controller.bossdata.bPoint)
    elseif  self.controller:compareCamp(DHBossController.CampType.CampB)  then
        -- body
        point =  tonumber(self.controller.bossdata.aPoint)
    end
     
    WorldController:call("openMarchDeploy", point, 1, 0, MarchMethodType.WORLD_HDBOSS_CAMP)
	
end

return DHBossEnemyNode
