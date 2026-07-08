

local CommonParticle = CommonParticle or {}


local DEFAULT_PATH = "particle/"
local WRITE_PATH = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"

local function createParByName(name,node)
    local fileName = DEFAULT_PATH..name..".plist"
    if not cc.FileUtils:getInstance():isFileExist(fileName) then
        fileName = WRITE_PATH..name..".plist"
    end
    local particle = ParticleController:call("createParticleForLua", fileName)
    if particle then
        particle:setContentSize(cc.size(9999, 9999))
        node:addChild(particle)
    end
    return particle
end

local function createPars(plistTbl,parent)
      local pars = {}
      for i,v in ipairs(plistTbl) do
          local par = createParByName(v,parent)
          if par then
             parent:addChild(par)
             table.insert(pars,par)
          end
      end
      return pars
end
CommonParticle.func = {}
local FUNC = CommonParticle.func
FUNC["1"] = function (parent)
    local tbl = {"DragonCristal_4_0","DragonCristal_4_1","DragonCristal_4_2"}
    createPars(tbl,parent)
end
FUNC["2"] = function (parent)--日常-每日好礼界(道具框) -integrateDailyRechargeView_V2
    local tbl = {"meirilibaoyouhua_lizi3"}
    createPars(tbl,parent)
end
FUNC["3"] = function (parent)--日常-每日好礼界（宝箱上特效）-Lua_GoldAdCommonFirstView
    local tbl = {"Rose_3","VIPGlow_3"}
    createPars(tbl,parent)
end
FUNC["4"] = function (parent1,parent2)--通用进度宝箱(f发光特效) -CommonProgressNode
    local tbl1 = {"Feedback_2","Feedback_3","Feedback_4"}--通用进度宝箱上(f发光特效)
    local tbl2 = {"Feedback_1"} ---通用进度宝箱下(f发光特效)
    createPars(tbl1,parent1)
    createPars(tbl2,parent2)
end
FUNC["5"] = function (parent)--通用进度宝箱(进度条特效) -CommonProgressNode
    local tbl = {"Loading_1","Loading_2","Loading_3"}
    createPars(tbl,parent)
end
FUNC["6"] = function (parent1,parent2)--日常神船传说(icon特效) -FreyrShipView
   local tbl1 = {"shenqi_1"}--日常神船传说(icon下特效)
   local tbl2 = {"shenqi_2"}--日常神船传说(icon上特效)
    createPars(tbl1,parent1)
    createPars(tbl2,parent2)
end
FUNC["7"] = function (parent)--道具框
    local tbl =  {"LordSuitY_0","LordSuitY_1","LordSuitY_2"}
    createPars(tbl,parent)
end
FUNC["8"] = function (parent)-- 每日必买礼包cell,MustBuyDailyLibaoCell
    local tbl = {}
    for i=1,8 do
        table.insert(tbl,"fangzhenlp_"..i)
    end
    local pars = createPars(tbl,parent)
    for i,v in ipairs(pars) do
        v:setDuration(-1)
        v:setLife(2)
    end
end
FUNC["9"] = function (parent)-- 入口icon上特效
    local tbl = {}
    for i=0,2 do
        table.insert(tbl,"QueueGlow_"..i)
    end
   createPars(tbl,parent)
end
FUNC["10"] = function (parent)-- 战场入口特效CrossServerActivityIcon
    local tbl = {"zhanchangrukou"}
    createPars(tbl,parent)
end
FUNC["11"] = function (parent)-- 战场入口特效CrossServerActivityIcon
    local tbl = {}
    for i=0,2 do
        table.insert(tbl,"LimitActive_"..i)
    end
  
    createPars(tbl,parent)
end

function CommonParticle:getCommonParFunc()
    return FUNC
end

return CommonParticle