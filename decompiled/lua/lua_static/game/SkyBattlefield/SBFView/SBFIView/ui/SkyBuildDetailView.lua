--天空战场集结(矿车和女神的集结UI)

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

local SkyBuildDetailView = class("SkyBuildDetailView", function()
    return PopupBaseView:create()
end)

local ccud = cc.UserDefault:getInstance()

-- 天空战场状态View
function SkyBuildDetailView:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")	
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build1_face")	
    local view = SkyBuildDetailView.new()
    Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyBuildDetailView_ui"):create(view, 0)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function SkyBuildDetailView:initView(data)
     
    self.type = data.type
    self.config = data.config
    self.dataDetail = data.dataDetail
   
    self:setTitleName(getLang("45000745"))

    local picName = skyController.getInstance():getbuildPicName(tonumber(self.type))
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(picName..".png")
    local spr = cc.Sprite:createWithSpriteFrame(frame)
    spr:setScale(0.4)
    --CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 230, true)
    self.ui.m_pCityNode:addChild(spr)
    
    local buildNname  =  skyController.getInstance():getbuildName(tonumber(self.type))
    self.ui.m_NameLabel:setString(buildNname)
    
    self.ui.m_defLabel1:setString(getLang("102206"))
    self.ui.m_defLabel2:setString(self.dataDetail.cityDef.."/"..self.dataDetail.cityDefMax)
   -- 115469 资源总量
    
    self.ui.m_stateLabel:setString(self:getStateString())

    
    
    return true
end

function SkyBuildDetailView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function SkyBuildDetailView:updateTimeLable()
     
    self.ui.m_timeLabel1:setVisible(false)
    self.ui.m_timeLabel2:setVisible(false)

    local  m_targetType = tonumber(self.type)
    if m_targetType == WorldCityType.SKYBATTLEFIELD_GODDESS then 

    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_INNER_GATE then 
    
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_OUTER_GATE then 
   
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_GATE_WAY then 
       
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_STRONGPOINT then 

        if tonumber(self.config.sky_build_state) ==   skyController .BuildState.destroy then 

            self.ui.m_timeLabel1:setVisible(true)
            self.ui.m_timeLabel2:setVisible(true)

        end 
   
        
    elseif m_targetType == WorldCityType.SKY_STRONGPOINT2 then 
        
    elseif m_targetType == WorldCityType.SKYBATTLEFIELD_TAX_STATION then 
      
    elseif m_targetType.m_targetType == WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE then 
      
    end 
end 
function SkyBuildDetailView:getStateString()
    if  tonumber(self.config.sky_build_state) ==   skyController .BuildState.destroy then 
        return getLang("115347" ) 
   -- else if tonumber(self.config.sky_build_state) ==   skyController .BuildState.destroy then 
    else 
        return "正常"
    end 

end 
function SkyBuildDetailView:isViewTimer()
    return tonumber(self.config.sky_build_state) ==   skyController .BuildState.destroy
end 

function SkyBuildDetailView:onEnter()
    
    if self:isViewTimer() then 
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
    end 
    
end

function SkyBuildDetailView:updateTime()

    local  nowTime =  GlobalData:call("getWorldTime")
    local  haveTime =  tonumber(self.config.skyoet)   - nowTime

    if  haveTime > 0 then 
        self.ui.m_timeLabel2:setString(CC_SECTOA(haveTime))
    else 
        self:closeSchedule()
    end 
end 
function SkyBuildDetailView:onExit()
    self:closeSchedule()
end


return SkyBuildDetailView