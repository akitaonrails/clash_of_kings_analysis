
local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")
SBFNpcTile = class("SBFNpcTile", function()
    return NewBaseTileLuaInfo:call("create")
end
)

local  SkyCityShopClubController = require("game.SkyCity.Shop.SkyCityShopClubController").getInstance()

-- local SkY_NPC_TYPE = {
--     SkyGuardian = 1,--苍穹守护者  内政 
--     HolyLightRanger = 2,--圣光游侠 军政管
--     JusticeHunter = 3,--正义猎手  商店
-- }

function SBFNpcTile:create( index )
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_inner_face")	
    local tile = SBFNpcTile.new(index)
    if tile:initView(index) then
        return tile
    end
end

function SBFNpcTile:ctor(index)
    self.cityIndex = index
end

function SBFNpcTile:initView( index )
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end
    
  
    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    -- dump(self.luaMap)
    self.myCampId = tonumber(skyController.getInstance().myCampId) 
    --如果还没有被占领 那默认为自己阵营
    self.buildCampId = skyController.getInstance():getBuildCampId(self.luaMap)

    if self.myCampId ~= self.buildCampId then 
       
        return false  
    end 
    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:refreshView(tonumber(self.luaMap.sky_npc))
    self:createShareBtn()
    return true
end

function SBFNpcTile:createShareBtn()
    local point = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
    local menuItem = SBFEController.getInstance():getShareButton(point,0)
    self:call("addNewNodeToRootNode", menuItem)
end

function SBFNpcTile:onEnter()
  Dprint("")
  --LuaScriptGuideController:getInstance():addUI("name", node)
end

function SBFNpcTile:onExit()
    Dprint("")
end


--  --天空战场军政官
--  ButtonSkyCommission =  3001, --天空战场任命
--  ButtonSkyConstruct =  3002, --天空战场修建
--  ButtonSkyArms =  3003, --天空战场军火
--  ButtonSkyCampRank =  3004, --天空战场阵营排行榜
--  ButtonSkyPersonRank=  3005, --天空战场个人排行榜

--  --天空战场内政官
--  ButtonSkyCamp =  3006, --天空战场阵营
--  ButtonSkyTask =  3007, --天空战场任务
 
--   --天空战场商店
--  ButtonSkyShop =  3008 --天空战场商店

-- local SkY_NPC_TYPE = {
--     SkyGuardian = 1,--苍穹守护者  内政 
--     HolyLightRanger = 2,--圣光游侠 军政管
--     JusticeHunter = 3,--正义猎手  商店
-- }
function SBFNpcTile:refreshView(type)
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    if self.myCampId ~= self.buildCampId then 
        self:call("setButtonCount", 0)
        return 
    end 
    
    if  type == 2 then   --苍穹守护者  内政 
          
        self:call("setButtonCount", 2) --
        setCallBack(getLang("52661079"), 2, self.skyCamp, TileButtonState.ButtonSkyCamp) 
        setCallBack(getLang("107500"), 3, self.skyTask, TileButtonState.ButtonSkyTask) 

        --  if skyController.getInstance().currentStage ==  SkyStageType.SKY_WAR then 
        --     self:call("setButtonCount",2) --
        --     setCallBack(getLang("52661079"), 2, self.skyCamp, TileButtonState.ButtonSkyCamp) 
        --     setCallBack(getLang("52661079"), 1, self.skyBuildInfo, TileButtonState.ButtonSkyBuildInfo)
        --     setCallBack(getLang("107500"), 3, self.skyTask, TileButtonState.ButtonSkyTask) 
        --  else
        --     self:call("setButtonCount", 2) --
        --     setCallBack(getLang("52661079"), 2, self.skyCamp, TileButtonState.ButtonSkyCamp) 
        --     setCallBack(getLang("107500"), 3, self.skyTask, TileButtonState.ButtonSkyTask) 
        --  end 
     --   ButtonSkyBuildInfo
        
  
    elseif type == 1 then  --军政官
        
        if skyController.getInstance():isbattlefieldLeader() then 
         
            self:call("setButtonCount", 4) 
            setCallBack(getLang("52661254"), 4, self.skyBattleRecord, TileButtonState.ButtonSkyRecord) 
            
            setCallBack(getLang("110064"), 1, self.skyCommission, TileButtonState.ButtonSkyCommission) 
            setCallBack(getLang("102171"), 2, self.skyConstruct, TileButtonState.ButtonSkyConstruct) 
            setCallBack(getLang("167096"), 3, self.skyArms, TileButtonState.ButtonSkyArms) 
           -- setCallBack(getLang("80000133"), 4, self.skyCampRank, TileButtonState.ButtonSkyCampRank) 
            
         else 
            self:call("setButtonCount", 3) --
            --setCallBack(getLang("110064"), 1, self.skyCommission, TileButtonState.ButtonSkyCommission) 
            setCallBack(getLang("102171"), 1, self.skyConstruct, TileButtonState.ButtonSkyConstruct) 
            setCallBack(getLang("167096"), 2, self.skyArms, TileButtonState.ButtonSkyArms) 
         
            setCallBack(getLang("52661254"), 3, self.skyBattleRecord, TileButtonState.ButtonSkyRecord) 
         end 
        
    elseif type == 3 then
        

        if not SkyCityShopClubController:checkSkyBattleOpen() then
            self:call("setButtonCount", 1) --
            setCallBack(getLang("9440073"), 1, self.skyShop, TileButtonState.ButtonSkyShop) 
        else
            self:call("setButtonCount", 2) --
            setCallBack(getLang("9440073"), 2, self.skyShop, TileButtonState.ButtonSkyShop) 
             setCallBack(getLang("672501"), 3, self.skyShopClub, TileButtonState.ButtonSkyShopClub) 
        end
     
    end 
    -- self:call("setButtonCount", 2)
    -- --  if CCCommonUtilsForLua:isFunOpenByKey("activity_visit_city") then
    -- --     self:call("setButtonCount", 3)
    -- --     setCallBack(getLang("681684"), 1, self.clickVisite, TileButtonState.ButtonBarracks_Reward)
    -- -- end
    --  setCallBack(getLang("41576003"), 1, self.information, TileButtonState.ButtonCommercial) -- 108730=说明
    --  setCallBack(getLang("41576038"), 2, self.scout, TileButtonState.ButtonScout) -- 108539=侦查   

   
end


--任命
function SBFNpcTile:skyCommission()
    
    SBFCampCtrl.getInstance():reqAppointOfficerData()
    self:closeTile()
end

--任命
function SBFNpcTile:skyCommission()
    
    SBFCampCtrl.getInstance():reqAppointOfficerData()
    self:closeTile()
end
--修建
function SBFNpcTile:skyConstruct()
    SBFCampCtrl.getInstance():reqScienceInfo()
    self:closeTile()
end
--军火
function SBFNpcTile:skyArms()
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFArmsShopView"):create()
    PopupViewController:addPopupInView(view)
    self:closeTile()
end

--阵营排行
function SBFNpcTile:skyCampRank()
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampRankView"):create()
    PopupViewController:addPopupInView(view)
 
    self:closeTile()
end

function SBFNpcTile:skyBuildInfo()
    local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyOptionBuildInfoView"):create()
    PopupViewController:addPopupInView(view)
    self:closeTile()
end 
--战场排行
function SBFNpcTile:skyBattleRank()
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleRankView"):create()
    PopupViewController:addPopupInView(view)
    self:closeTile()
end

--个人排行
function SBFNpcTile:skyPersonRank()
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleCurRankView"):create()
    PopupViewController:addPopupInView(view)
    self:closeTile()
end

--战斗记录
function SBFNpcTile:skyBattleRecord()
    if SBFCampCtrl.getInstance().m_curMainFSM ~= SkyMainStageType.SKY_FIGHT then
       return
    end

    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleRecordView"):create()
    PopupViewController:addPopupView(view)
    self:closeTile()
end

--阵营
function SBFNpcTile:skyCamp()
    -- local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampView"):create()
    -- PopupViewController:addPopupInView(view)
    SBFCampCtrl.getInstance():reqCampDetail(1)
    self:closeTile()
end


--任务
function SBFNpcTile:skyTask()
    SBFCampCtrl.getInstance():reqCampTask(0)
    --local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampTaskView"):create()
    --PopupViewController:addPopupInView(view)
    
    self:closeTile()
end

--商店
function SBFNpcTile:skyShop()
    SBFCampCtrl.getInstance():reqShopData("141")
    self:closeTile()
end

function SBFNpcTile:skyShopClub()
      local view = Drequire("game.SkyCity.Shop.SkyCityShopView1"):create()
      PopupViewController:addPopupView(view)
  -- SkyCityShopClubController:createView()
    self:closeTile()
end

function SBFNpcTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    
    self:call("closeThis")
end
