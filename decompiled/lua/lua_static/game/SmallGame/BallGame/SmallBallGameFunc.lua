

local SmallBallGameFunc = SmallBallGameFunc or {}

function SmallBallGameFunc:getBuildLevel(buildkey)
    local level = 0
    local buildType = tonumber(buildkey)
    if buildType == FUN_BUILD_MAIN then
        level =  FunBuildController:call("getMainCityLv") 
        if level == 30 then
            level = level + FunBuildController:call("getMainCityHonorLv")  
        end
    else
        level = FunBuildController:call("getBuildLvByType", buildType)
    end
    return level 
end
--------关卡解锁条件-----------
function SmallBallGameFunc:unlockType1(para)
    --{0}建筑达到x级
    local temp = string.split(para,",")
    local buildkey = temp[1]
    local level=  SmallBallGameFunc:getBuildLevel(buildkey)
    local isUnlock = level > tonumber(temp[2])
    local buildName =  CCCommonUtilsForLua:call("getPropByIdGroup","building",buildkey,"name")
    local desc = getLang("52381225",getLang(buildName))
    
    return isUnlock,desc
end
function SmallBallGameFunc:unlockType2(para)
    --领主等级达到x级
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local level = playerInfo and playerInfo:getProperty("level") or 0
    local isUnlock = level >= tonumber(para)
    local desc = getLang("52381224",para)
    return isUnlock,desc
end
function SmallBallGameFunc:unlockType3(para)
    --天空之境达到x级
    local thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    local isUnlock = thCtrl.curExploreLv and thCtrl.curExploreLv >= tonumber(para)
    local desc = getLang("52396222",para)
    return isUnlock,desc
end

--------胜利条件----------
--胜利条件类型1 涂满格子
function SmallBallGameFunc:winType1(mapConfig,para)
    --涂满格子
    local isWin = true
    for i,v in ipairs(mapConfig) do
        if v.collision == "0" and not v.isCrossed  then
            isWin = false
            break
        end
    end
    local desc = getLang("52396225")
    return isWin,desc
end
---------失败条件----------
--失败条件类型2超过限制步数
function SmallBallGameFunc:failedType2(mapConfig,para,otherPara)
    local isFailed = otherPara >= tonumber(para)
    local desc = getLang("52396226")
    return isFailed,desc
end
--失败条件类型3超过规定时间
function SmallBallGameFunc:failedType3(mapConfig,para,otherPara)
    local isFailed = otherPara <= 0
    local desc = "超过限制时间dialog"
    return isFailed,desc
end
return SmallBallGameFunc