local KingdomTransDonateView = class("KingdomTransDonateView", function()
 return PopupBaseView:create() 
end)


local default_ccb_ui = "game.FestivalActivities.kingdomTrans.KingdomTransDonateView_ui"

function KingdomTransDonateView:ctor(heroId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	
	
    self.controller =  require("game.FestivalActivities.kingdomTrans.KingdomTransHerosViewController").getInstance()
    self.heroId = heroId
	
end

function KingdomTransDonateView:create(heroId, ccb_ui) 

	
	 --CCLoadSprite:call("loadDynamicResourceByName", "57394_face")

	local node = KingdomTransDonateView.new(heroId,ccb_ui)
	if node:initNode() then return node end
end

function KingdomTransDonateView:initNode( )	
    self:addParticleCanRwd(self.ui.m_rwdParNode)  
       self:refreshUI()  
    
	return true
end




function KingdomTransDonateView:refreshUI()
    dump( self.controller:getDonateData(self.heroId),"KingdomTransDonateView-------")
    self.ui:setTableViewDataSource("m_listTableView",  self.controller:getDonateData(self.heroId))
    self.ui.m_progressOldRoot:setVisible(false)
    self.ui.m_progressNewRoot:setVisible(false)
    if self.controller:isNewProgress() then
        self.ui.m_progressNewRoot:setVisible(true)
        self:refreshProgressView()
    else
        self.ui.m_progressOldRoot:setVisible(true)
        local text =  tonumber(self.controller.targetDonatePoints) < 0 and "max" or (self.controller.todayDonatePoints.."/"..self.controller.targetDonatePoints)
        
        self.ui.m_lbPro:setString(text)

        --self.ui.m_btnGetReward:setEnabled(self.controller.todayDonatePoints >= self.controller.targetDonatePoints and self.controller.targetDonatePoints > 0)

        local progress = 0
        if self.controller.targetDonatePoints < 0 then
            progress = 1

        else
            progress = math.min(1,self.controller.todayDonatePoints/self.controller.targetDonatePoints)   

        end
        

        self.ui.m_barPro:setScaleX(progress)

        local point = self.controller.targetDonatePoints - self.controller.todayDonatePoints < 0 and 0 or self.controller.targetDonatePoints - self.controller.todayDonatePoints
        
        self.ui.m_lbDesc:setString(getLang("650225",point))
        local desc = ""
        ---达到上限
        if tonumber(self.controller.targetDonatePoints) < 0 then
            desc = getLang("650264")
        elseif point == 0 then
            desc = getLang("650263") 
        else
            desc = getLang("650225",point)
        end
        self.ui.m_lbDesc:setString(desc)
        
        self:refreshRewardNode()
    end
end

function KingdomTransDonateView:onEnter()
	--self:setTitleName(getLang("350236"))
   registerScriptObserver(self, self.refreshUI, "KingdomTransDonateView_refresh")
   registerScriptObserver(self, self.getRewardData, 'MSG_GET_REWARD_DETAIL_BACK')
   
end

function KingdomTransDonateView:onExit()	
    unregisterScriptObserver(self, "KingdomTransDonateView_refresh")
    unregisterScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
   
    
end
function KingdomTransDonateView:onClickReward( ... )

   Dprint("KingdomTransDonateView----000000-", self.controller.todayDonatePoints ,self.controller.targetDonatePoints)
    
   if self.controller.todayDonatePoints >= self.controller.targetDonatePoints and self.controller.targetDonatePoints > 0 then
          self.controller:reqDonateGetReward(1)
   else
      local data = GlobalData:call("getCachedRewardData", self.controller.donateReward)
      local rewardData = arrayToLuaTable(data)
      dump(self.controller.donateReward,"KingdomTransDonateView-----")
     if #rewardData > 0 then
         local boxInfoView = Drequire("game.WelfareIntegrate.signIn.integrateSignInRewardView"):create(self.controller.donateReward)
         PopupViewController:call("addPopupView", boxInfoView)
     else
         GlobalData:call("requestRewardData", self.controller.donateReward)
     end
    

   end
    
end

function KingdomTransDonateView:getRewardData( ... )
    if not self.controller:isNewProgress() then
        local boxInfoView = Drequire("game.WelfareIntegrate.signIn.integrateSignInRewardView"):create(self.controller.donateReward)
        PopupViewController:call("addPopupView", boxInfoView)
    end
end

function KingdomTransDonateView:onClickBtnBack()
	  PopupViewController:call("removePopupView", self)
end

function KingdomTransDonateView:getState()
    if self.controller.todayDonatePoints >= self.controller.targetDonatePoints 
        and self.controller.targetDonatePoints > 0 then
        return 1
    else
        return 0
    end
end

function KingdomTransDonateView:refreshRewardNode()
    local state = self:getState()

    if state == 1 then
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rwdBoxSp, false)
        self.ui.m_rwdParNode:setVisible(true)
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_rwdBoxSp, true)
        self.ui.m_rwdParNode:setVisible(false)
    end
end

function KingdomTransDonateView:addParticleCanRwd(root)
    -- 显示可领取特效
    local prefix = "Feedback_"
    local count = 4
    for i = 2, count do
        local particle = ParticleController:call("createParticle", prefix .. i)
        particle:setPositionType(1)
        particle:setContentSize(cc.size(1000, 1000))
        root:addChild(particle)
    end
    local particle2 = ParticleController:call("createParticle", "Feedback_1")
    particle2:setContentSize(cc.size(1000, 1000))
    particle2:setPositionType(1)
    root:addChild(particle2)

    root:setScale(1.5)
end

function KingdomTransDonateView:refreshProgressView()
    local progressData = self.controller:getProgressData()
    if not progressData then
        return 
    end
    local arr = progressData.index2ScoreStr and #progressData.index2ScoreStr > 0 and string.split(progressData.index2ScoreStr, "|") or {}
    local scoreArr = {}
    for _, v in pairs(arr) do
        local id_score = v and string.split(v, ";")
        scoreArr[tonumber(id_score[1])] = id_score[2]
    end
    arr = progressData.index2RewardStr and #progressData.index2RewardStr > 0 and string.split(progressData.index2RewardStr, "|") or {}
    local rewardArr = {}
    for _, v in pairs(arr) do
        local id_reward = v and string.split(v, ";")
        rewardArr[tonumber(id_reward[1])] = id_reward[2]
    end

    arr = progressData.processBoxStr and #progressData.processBoxStr > 0 and string.split(progressData.processBoxStr, ";") or {}
    local gainedArr = {}
    if arr then
        for _, v in pairs(arr) do
            gainedArr[tonumber(v)] = true
        end
    end

    local progressArr = {}
	for k, v in pairs(scoreArr or {}) do
        if v then
            local one = {
                index = k,
                target = v,
                reward = rewardArr[k],
                gained = gainedArr[k] or false,
            }
            -- table.insert(progressArr, one)
            progressArr[k] = one
		end
	end
    local process = tonumber(progressData.process or 0)
    local view = createACommonProgressView(progressArr, process, 
        function(one)
            self.controller:requestRewardOfProgressBar(one.index or 1)
        end
    )
    if view then
        if self.progressView then
            self.progressView:removeFromParent()
            self.progressView = nil
        end
        self.ui.m_progressNode:addChild(view)
        self.progressView = view
    end
end


return KingdomTransDonateView