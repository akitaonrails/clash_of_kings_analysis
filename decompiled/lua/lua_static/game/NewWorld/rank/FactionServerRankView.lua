local FactionServerRankView = class("FactionServerRankView", PopupBaseView)


local  ctl =  require('game.NewWorld.FactionController').getInstance()

function FactionServerRankView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"VampireRankView.ccbi",0,nil,true,
    {'onClickBtnTab1','onClickBtnTab2'})
end

function FactionServerRankView:create(nowRound,config)
    
    local view = FactionServerRankView.new()
   
	view:initView(config)
    
    return view
    
end 

function FactionServerRankView:initView(config)
    self.ui.m_rankRoot:setVisible(false)
    self.ui.m_nodeTop:setVisible(false)
    local size = self.ui.m_rankNode:getContentSize()
    self.ui.m_rankNode:setContentSize(CCSize(size.width, size.height + 64))
    self.m_rankTbl = {}
    self:initStaticTxt()
    self:showRankInfo()
    
    self.selfkingdomInfo = ctl:getFactionKingdomInfoData().kingdomInfo
    local selfGroupId = self.selfkingdomInfo.groupId


    self.groupId =  config and  config.id or selfGroupId   --要显示的轮次  
    self.roundId = 0
    self.defaultGroupId = 0  --当前轮次和id
    self.defaultRoundId = 0 
    
    self.winSize = cc.Director:sharedDirector():getIFWinSize()
    self:setContentSize(self.winSize)
    
   

    if  CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_rank_history") then 
        self:intWarZoneView()
        self:intTurnView()

        if  self.groupId ~=  selfGroupId then  
            self:updateRankLayer()
        end 
    end 
   
     

    return true
end


function FactionServerRankView:initStaticTxt()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang("52515251"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang("52515252"))
    -- self.ui.m_historyTxt:setString(getLang("660017"))
end

function FactionServerRankView:onCleanup()
end

function FactionServerRankView:onEnter()
    self.ui.m_titleTxt:setString(getLang("52248027"))
    UIComponent:call("showPopupView", 1)
end

function FactionServerRankView:onExit()
end

function FactionServerRankView:showRankInfo()
    local params = {
        viewSize = self.ui.m_rankNode:getContentSize(),
        id = "35366071",
    }
    self.rankView = Drequire("game.NewWorld.rank.FactionRankLayer"):create(params)
    self.ui.m_rankNode:addChild(self.rankView)
end


function FactionServerRankView:intWarZoneView()
    
    local params = {}
    params.arr = {}

    local config  = ctl:getKingdomMapConfig()
    
    local selfGroupId = self.selfkingdomInfo.groupId
    local choseIndex = 0

    if next(config) == nil then  return end 
    for index = 1 ,#config do 

        local v = config[index]
        
        local value = {}

        value.valueKey = v.id 
        value.valueString = getLang(v.name)  
        params.arr[#params.arr + 1] =  value
        
        if tostring(self.groupId) == tostring(v.id) then 
            choseIndex = index
        end 

    end

    params.choseIndex =  choseIndex
    self.defaultGroupId = selfGroupId
    --self.groupId = selfGroupId
    params.changeEventKey = "history_rank_update"
    self.mWarzoneView = Drequire("game.NewWorld.FactionRankWarzoneNode"):create(params)
    self:addChild(self.mWarzoneView)

    self.mWarzoneView:setChangeSelectFunc(function(config)
          self.groupId =    config.valueKey
          self:updateRankLayer()
     end )
      
     local lable = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
     lable:setAnchorPoint(0, 0.5)
     lable:setColor(cc.c3b(184,172,132))

     lable:setString(getLang("52248275")..":")  
     lable:setPosition(20 , self.winSize.height - 120)
     self:addChild(lable)

     self.mWarzoneView:setPosition(25 +  lable:getContentSize().width + 75  , self.winSize.height - 120)
end 




function FactionServerRankView:intTurnView()
    
    local params = {}
    params.arr = {}

    
    self.roundId =  tonumber(self.selfkingdomInfo.curTurn) --初始化 
    self.defaultRoundId =   tonumber(self.selfkingdomInfo.curTurn)
    local choseIndex = 0
    for index = 1 ,self.defaultRoundId do 

        local value = {}

        value.valueKey = index
        value.valueString = index.."/"..self.defaultRoundId
        params.arr[#params.arr + 1] =  value
       

    end

    params.choseIndex =   self.defaultRoundId
    params.changeEventKey = "history_rank_update"
    self.mTurnView = Drequire("game.NewWorld.FactionRankWarzoneNode"):create(params)
    self:addChild(self.mTurnView)

    self.mTurnView:setChangeSelectFunc(function(config)
           self.roundId = config.valueKey
           self:updateRankLayer()
     end )
    

     local lable = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
     lable:setAnchorPoint(0, 0.5)
     lable:setColor(cc.c3b(184,172,132))

     lable:setString(getLang("500118")..":")  
     lable:setPosition(self.winSize.width - 220 , self.winSize.height - 120)
     self:addChild(lable)

  

     self.mTurnView:setPosition(self.winSize.width - 100 , self.winSize.height - 120)
end 

function FactionServerRankView:updateRankLayer()

    if  self.roundId ==  self.defaultRoundId and  self.groupId == self.defaultGroupId then 
          
        if  self.rankView then 
            self.rankView:setVisible(true) 
            self.rankView:updateRankView()
        end 
        
        if  self.historyRankView then   self.historyRankView:setVisible(false) end 

      
    else 
        if  self.rankView then self.rankView:setVisible(false) end 
         
        if  not self.historyRankView then 
             
            local params = {
                viewSize = self.ui.m_rankNode:getContentSize(),
                id = "35366071",
                groupId =  tonumber(self.groupId),
                turn =  tonumber(self.roundId),
            }



            self.historyRankView = Drequire("game.NewWorld.rank.FactionHistoryRankLayer"):create(params)
            self.ui.m_rankNode:addChild(self.historyRankView)
        else 
            self.historyRankView:updateHistoryRankViwe(tonumber(self.groupId),tonumber(self.roundId))
        end 

        if  self.historyRankView then 
            self.historyRankView:setVisible(true) 
        end 
    end 
end 



return FactionServerRankView