
--天空战场内管理类
local SkyCampWarController = class("SkyCampWarController")


local _SkyCampWarController = _SkyCampWarController or nil
function SkyCampWarController.getInstance()
    if not _SkyCampWarController then
        _SkyCampWarController = SkyCampWarController.new()
        _SkyCampWarController:init()
    end
    return _SkyCampWarController
end

function SkyCampWarController:ctor()
    
end

function SkyCampWarController:init()
    self.mTeamMap = {}
    self.mTeamMap.list = {}
    self.mTeamMap.list2 = {}
    self.mTeamMap.rootACar = {} -- 系统集结马车
    self.mTeamMap.rootACity = {} --系统集结城堡
end 
function SkyCampWarController:purge()
	
end

function SkyCampWarController:purge()
	
end

function SkyCampWarController:OpenSkyBossAssembleView(tbl)
	local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	local nums = SkyBattlefieldController.atkBossNum
	if not SkyBattlefieldController:isbattlefieldOfficialAndLeader() and  CCCommonUtilsForLua:isFunOpenByKey('sky_open_all_camp_team') == false then 
		CCCommonUtilsForLua:call("flyText", getLang("52661085"))
		return
	end
	if nums <= 0 then
		CCCommonUtilsForLua:call("flyText",getLang("52661354"))
		return 
	end
	local data = {}
	data.type = WorldCityType.ActBossTile
	data.index = tbl.index
	data.config =  {}
    self:OpenSkyAssembleView(data)
end 

function SkyCampWarController:OpenSkyAssembleView(parmas)
	local data = {}
	data.type = parmas.type
	data.index = parmas.index
	data.config = parmas.config
    local bType = parmas.bType or 1
	local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyAssembleView"):create(bType,data)
	PopupViewController:addPopupView(view)
end 

function SkyCampWarController:openSkyCampWarView()  --打开战争详情
    
    local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampWarView"):create()
    PopupViewController:addPopupInView(view)
   
end 

function SkyCampWarController:openSkyCampWarDetailView(data)  --打开战争详情
    

    self:reqSkyCampWarDetail(data.teamId,data.isMoveTag)
    -- local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampWarDetailView"):create(data)
    -- PopupViewController:addPopupInView(view)
   
end 

function SkyCampWarController:reqSkyCampWar()  --当前改名状态
    local params = {}
    
    utils.requestServer('campTeam.ls', params, nil, function ( tbl )

         self.mTeamMap = {}
         self.mTeamMap.list = {}
         self.mTeamMap.list2 = {}
         
         self.mTeamMap.rootACar = {} -- 系统集结马车
         self.mTeamMap.rootACity = {} --系统集结城堡
        
        local function setLiset(oData,nData)
            for  k ,v in pairs(oData or {}) do 
            
                if v.teamType == "3" then 
                    table.insert(self.mTeamMap.rootACar,v)
                elseif v.teamType == "4" then 
                    table.insert(self.mTeamMap.rootACity,v)
                else 
                     table.insert(nData,v)
                   
                end 
            end 
        end
         
        setLiset(tbl.list,self.mTeamMap.list)
        setLiset(tbl.list2,self.mTeamMap.list2)
        
        local isView = (#self.mTeamMap.list > 0) or (#self.mTeamMap.list2 > 0)
        gNotifierCenter:trigger("SkyCampWarMassNodeIcon_view",isView)
        gNotifierCenter:trigger("update_skyCampWar_info",self.mTeamMap)
 
       
	end )
end


function SkyCampWarController:removeTeamByTeamId(teamId,arr)

    for k,v in ipairs(arr or {}) do 
       if v.teamId == teamId then 
         table.remove(arr,k)
         return true;
       end 
   end 
   
   return false 
end 
function SkyCampWarController:updateTeamMap(teamId)
      
    local  list = {self.mTeamMap.list,self.mTeamMap.list2,self.mTeamMap.rootACar,self.mTeamMap.rootACity}

    
     for k,v in ipairs(list or {}) do 
      
       if  self:removeTeamByTeamId(teamId,v) then 
         break
       end 
   end 


    gNotifierCenter:trigger("SBFM_DeleteAggregationQueue",teamId)

   
   if  #self.mTeamMap.list2 == 0 and #self.mTeamMap.list == 0 then 
     gNotifierCenter:trigger("SkyCampWarMassNodeIcon_view",false)
   end 
 
end 

function SkyCampWarController:reqSkyReturn(uid,teamId,isMoveTag)  --当前改名状态
    local params = {}
    
    if isMoveTag then 

        if teamId then 
            params =   {{"uuid", CCString:create(uid)},{"teamId", CCString:create(teamId)},{"isSkyCaravan", CCInteger:create(1)}}
        else 
            params =   {{"uuid", CCString:create(uid)},{"isSkyCaravan", CCInteger:create(1)}}
        end 
     
    else 
        if teamId then 
            params =   {{"uuid", CCString:create(uid)},{"teamId", CCString:create(teamId)}}
        else 
            params =   {{"uuid", CCString:create(uid)}}
        end 
       
    end 

    utils.requestServer('campTeam.return', params, nil, function ( tbl )

        if tbl.errorCode and tbl.errorCode ~= "" then 
            CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
        else 
            gNotifierCenter:trigger("update_skyCampWar_return",tbl)
            gNotifierCenter:trigger("darts_troop_cancel",tbl)
        end 
       
	end )
end


function SkyCampWarController:reqSkyCampWarDetail(uuid,isMoveTag,call_func)  --当前改名状态
    local params = {}

    if isMoveTag then 
        params =   {{"teamId", CCString:create(uuid)},{"isSkyCaravan", CCInteger:create(1)}}
    else 
        params =   {{"teamId", CCString:create(uuid)}}
    end 
  
    utils.requestServer('campTeam.info', params, nil, function ( tbl )
      local data = {}
      data.teamDetail = tbl
      data.teamId = tbl.infoDic.teamId
      data.isMoveTag = (tbl.infoDic.isSkyCaravan == 1) 
      

      if call_func then 
        call_func(data)
      else 
         if tbl.campBattleTeam.teamType == "3" or tbl.campBattleTeam.teamType == "4" then 
         local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampWarDetailRootView"):create(data)
           PopupViewController:addPopupInView(view)
         else 
            local view = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampWarDetailView"):create(data)
            PopupViewController:addPopupInView(view)
         end 
      end 
      
    
        --gNotifierCenter:trigger("update_skyCampWarDetail_info",tbl)
	end )
end

function SkyCampWarController:reqSkyCampWarReturn(uuid)  --遣返
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('campTeam.return', params, nil, function ( tbl )
      --  gNotifierCenter:trigger("update_skyCampWarDetail_info",tbl)
	end )
end

function SkyCampWarController:reqSkyCampWarCancel(uuid,isMoveTag)  --遣返
    local params = {}
    if isMoveTag then 
        params =   {{"teamUid", CCString:create(uuid)},{"isSkyCaravan", CCInteger:create(1)}}
    else 
        params =   {{"teamUid", CCString:create(uuid)}}
    end 
  

    utils.requestServer('campTeam.cancel', params, nil, function ( tbl )
        gNotifierCenter:trigger("update_skyCampWar_cancel",tbl)
	end )
end

function SkyCampWarController:checkIcon()
    local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
	if skyController:isSkyBattlefield() then 
        self:tryCreateIcon()
        self:tryCreateIconCart()
        self:tryCreateIconRootAssemble()
        self:reqSkyCampWar()
    end 
end
function SkyCampWarController:getIconConfig()
    return {iconName = "game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampWarMassNodeIcon", iconType = 7, order = 2, scene = 'rightDown'}
end

function SkyCampWarController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function SkyCampWarController:tryShowIcon( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "visibility",
    visible=isShow}) 
end

function SkyCampWarController:tryDestroyIcon(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

function SkyCampWarController:getIconConfigCart()
    return {iconName = "game.SkyBattlefield.SBFView.SBFIView.ui.SkyMineCartNodeIcon", iconType = 7, order = 2, scene = 'rightDown'}
end
-- 矿车图标
function SkyCampWarController:tryCreateIconCart()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfigCart(), eventType = "create"})
end

function SkyCampWarController:tryShowIconCart( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfigCart(),eventType = "visibility",
    visible=isShow}) 
end

function SkyCampWarController:tryDestroyIconCart(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfigCart(),eventType = "destroy"}) 
end



-- 矿车图标
function SkyCampWarController:tryCreateIconRootAssemble()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getRootAssembleIconConfig(), eventType = "create"})
end

function SkyCampWarController:tryShowIconRootAssemble( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getRootAssembleIconConfig(),eventType = "visibility",
    visible=isShow}) 
end

function SkyCampWarController:tryDestroyIconRootAssemble(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getRootAssembleIconConfig(),eventType = "destroy"}) 
end


function SkyCampWarController:getRootAssembleIconConfig()
	return {iconName = "game.SkyBattlefield.SBFCamp.ui.SBFRootAssembleIcon", iconType = 7, order = 2, scene = 'rightDown'}
end
return SkyCampWarController
