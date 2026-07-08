--宠物引导控制类  最终版 去掉步骤记录
local NCPetGuideCtl = class("NCPetGuideCtl")
local _NCPetGuideInstance = nil

local PET_GUIDE_STR = "NCPetGuide_end"

function NCPetGuideCtl.getInstance()
    if  _NCPetGuideInstance == nil then
        _NCPetGuideInstance = NCPetGuideCtl.new()
    end
    return _NCPetGuideInstance
end


function NCPetGuideCtl:ctor()
   -- if not self:isOpen() then return end
    local buildInfo = NCFunBuildController:getInstance():getBuildInfoByBuildingkey( FUN_NC_BUILD_MAIN_ID)
    if  not buildInfo then return end
    if not self:isFinishLevel() then
        registerScriptObserver(self, self.nightCityUpdate, "msg_refreash_build_upgrade")
    end
    self.petModel = NCPetController:getInstance():getPetModel()
    self.isGetIconReward = false
 
end

function NCPetGuideCtl:purge()
    unregisterScriptObserver(self, "msg_refreash_build_upgrade")
   _NCPetGuideInstance = nil
end
function NCPetGuideCtl:nightCityUpdate(ref)
    if ref and tonumber(ref:getCString()) ==  FUN_NC_BUILD_MAIN_ID then
        self:startGuide()
    end
   
end

function NCPetGuideCtl:startGuide()
    if not self:isOpen() then return end
    if not self:isFinishLevel() then return end
    if not FunBuildController:call("IsHaveRecordeByKey", PET_GUIDE_STR) then
        PopupViewController:call("removeAllPopupView")
        self:checkIcon()
    else
        self:purge()
    end
end
function NCPetGuideCtl:isFinishLevel()
    local guidelv = CCCommonUtilsForLua:getPropByIdGroup("data_config","night_pet_guide","k3")
    local buildInfo = NCFunBuildController:getInstance():getBuildInfoByBuildingkey( FUN_NC_BUILD_MAIN_ID)
    if not buildInfo then
        return false
    end
    local level = buildInfo:getProperty('level')
    guidelv = guidelv == "" and "20" or guidelv
   
    return level >= tonumber(guidelv)
end
function NCPetGuideCtl:setGuideEnd()
    FunBuildController:call("SendRecordeToServer", PET_GUIDE_STR)
end
function NCPetGuideCtl:parseServerData(dict)
    -- 服务器数据
    if dict then
        local petObj =  dict:objectForKey("petObj") 
        if petObj then
            local data = dictToLuaTable(petObj)
            self.isGetIconReward = data.guideReward == "1"
            if data.guideReward == "1" then
                --已经领取过重新登录，断掉引导,结束
                self:setGuideEnd()
            end
        end
    end
end
--请求领取引导icon奖励
function NCPetGuideCtl:reqGuideIconReward(callback)
   utils.requestServer( 'nightPet.guideReward', 
            {}, nil, function ( tbl )
                --dump(tbl,"reqGuideIconReward--tbl-",10)
               if callback then
                  callback()
               end
               self.isGetIconReward = true
               if not table.isNilOrEmpty(tbl.rewards) then
                  createTableFlyReward(tbl.rewards)
               end
               self:tryDestroyIcon()
            end ,nil)
end


function NCPetGuideCtl:getSpeItemId()
    local speItemId = CCCommonUtilsForLua:getPropByIdGroup("data_config","night_pet_guide","k2")
    return  speItemId == "" and  "36008826" or speItemId
end  


--引导是否开启
function NCPetGuideCtl:isOpen()
    --if isCrossServerNow() then return false end
    
    if CCCommonUtilsForLua:isFunOpenByKey("night_pet_guide") == false then return false end
    return true
end

function NCPetGuideCtl:checkIcon()
   --self.isGetIconReward = FunBuildController:call("IsHaveRecordeByKey", PET_GUIDE_STR)
   if self.isGetIconReward == false  then
        self:tryCreateIcon()
    end
end

--宠物icon
function NCPetGuideCtl:getIconConfig()
    return {iconName = "game.NightCity.nightPet.NCPetGuide.NightPetIcon", iconType = 11, scene = 'night',guide = "LUA_btn_NightPetIcon", order="1000"}
end
function NCPetGuideCtl:tryCreateIcon()
    
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
  
end

function NCPetGuideCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end


return NCPetGuideCtl
