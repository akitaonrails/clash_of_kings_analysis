-- @Author: yanwei
-- @Date: 2021-05-19 11:44:05
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-19 11:44:05
-- 建筑配置相关
local NCBuildResCell = Drequire('game.NightCity.building.NCBuildResCell')

-- 建筑文件
NCBuildPath = {
    ['commonPath'] = 'game.NightCity.building.NCFunBuild', --基类
    ['commonPathSpe'] = 'game.NightCity.building.NCSpeBuild', --基类
}

-- btn按钮文件
NCBuildBtnsPath = {
    ['commonPath'] = 'game.NightCity.building.NCBtnsConfigBase', --基类
    ['commonPathSpe'] = 'game.NightCity.building.NCBtnsConfigBase', --基类
    ['450000'] = 'game.NightCity.mainCity.MainBtnsConfig', --主城
    ['451000'] = 'game.NightCity.church.ChurchBtnsConfig', --礼拜堂
    ['452000'] = 'game.NightCity.campsite.CampsiteBtnsConfig', --营地
    ['454000'] = 'game.NightCity.dockCity.DockBtnsConfig', --码头
    ['453000'] = 'game.NightCity.hospital.HospitalBtnsConfig', --医院

    ['8880001'] = 'game.NightCity.nightPet.NCPetBtnsConfig', --魔宠训练所
}

-- 建筑状态文件
NCBuildStatePath = {
    ['commonPath'] = 'game.NightCity.building.NCFunBuildState', --基类
    ['commonPathSpe'] = 'game.NightCity.building.NCSpeBuildState', --基类
    ['450000'] = 'game.NightCity.mainCity.MainBuildState', --主城
    ['454000'] = 'game.NightCity.dockCity.DockBuildState', --码头
}

-- 特殊建筑配置
NCSpeBuildingConfig = {
    ['8880001'] = {pos = 1000, name = '52236981', isShow = function ()
        -- 显示
        return NCPetController:getInstance():isOpen()
    end, isOpen = function()
        -- 开放
        return NCPetController:getInstance():isOpenByLevel(true)
    end}, -- 52236981=魔宠森林
}

-- 建筑详情中cell
local NCBuildDetailFunc = {}
local _detailCellH = 50
function NCBuildDetailFunc.createNCHospital(params)
    -- 医院
    local buildInfo, curX, curY, parent = params.buildInfo, params.curX, params.curY, params.parent
    -- cell1 cell2 从下往上
    local sum = ArmyController:call("getInstance"):call("getMaxNumByType",TREAT_ARMY)
    local sumOri = ArmyController:call("getInstance"):call("getMaxNumByType",TREAT_ARMY, true)
    local addMsg = '+'..CC_CMDITOA(sum - sumOri)
    local cell1 = NCBuildResCell:create("science_icon.png", getLang("102217"), CC_CMDITOA(sumOri));
    cell1:setAddInfo(addMsg)
    cell1:showHelpBtn(getLang('102165'))
    parent:addChild(cell1)
    cell1:setPosition(ccp(curX, curY))
    curY = curY+_detailCellH

    local para1 = tonumber(buildInfo:getProperty('para')[1]) or 0
    local cell2 = NCBuildResCell:create("science_icon.png", getLang("102215"), CC_CMDITOA(para1))
    parent:addChild(cell2)
    cell2:setPosition(ccp(curX, curY))
    curY = curY + _detailCellH
    return curX, curY
end

function NCBuildDetailFunc.createNCCamp(params)
    local buildInfo, curX, curY, parent = params.buildInfo, params.curX, params.curY, params.parent
    -- cell1 cell2 从下往上
    local treatNum = buildInfo:getProperty('para2')
    local speed = buildInfo:getProperty('para3')
    local tmpStr = CC_CMDITOA(speed).."%"
    local cell1 = NCBuildResCell:create("science_icon.png", getLang("5000080"), tmpStr);
    parent:addChild(cell1)
    cell1:setPosition(ccp(curX, curY))
    curY = curY+_detailCellH

    local cell2 = NCBuildResCell:create("science_icon.png", getLang("5000079"), CC_CMDITOA(treatNum));
    parent:addChild(cell2)
    cell2:setPosition(ccp(curX, curY))
    curY = curY+_detailCellH

    return curX, curY
end
NCBuildDetailNodePath = {
    ['453000'] = NCBuildDetailFunc.createNCHospital, -- 医院
    ['452000'] = NCBuildDetailFunc.createNCCamp, -- 营地
}


-- 建筑升级中的描述
local function getAddStr(curPara, nextPara, isPercent, isAdd)
    -- 格式化add
    local ret = ''
    if isAdd then
        ret = '+'
    end
    local add = tonumber(nextPara)-tonumber(curPara)
    ret = ret..add
    if isPercent then
        ret = ret..'%'
    end
    return ret
end

local function createCommonUpgrade(params, configs)
    local maxNum = #configs
    local buildInfo = params.buildInfo
    local nextLevelParas = buildInfo:getProperty('nextLevelParas')
    nextLevelParas = string.split(nextLevelParas, ',')
    local infoPara = buildInfo:getProperty('para')
    
    for i = 1, maxNum do
        local cfg = configs[i]
        local idx = cfg.idx
        if #nextLevelParas>=idx and #infoPara>=idx then
            local para1Node = params['m_para'..i..'Node']
            local para1Name = para1Node:getChildByTag(1)
            local para1Num = para1Node:getChildByTag(2)
            local next1Num = para1Node:getChildByTag(3)
            
            para1Node:setVisible(true)
            para1Name:call('setString', cfg.dialog)
            para1Num:call('setString', infoPara[idx])
            next1Num:call('setString', getAddStr(infoPara[idx], nextLevelParas[idx], cfg.percent, cfg.add))
        end
    end
end

local function createNCHospitalUpgrade(params)
    local config = {
        {idx = 1, dialog = getLang('671416'), percent = false, add = true}--671416=伤兵容量
    }
    createCommonUpgrade(params, config)
    return #config
end

local function createNCCampUpgrade(params)
    local config = {
        {idx = 2, dialog = getLang('52227005'), percent = false, add = true}--52227005=永夜军团士兵训练数量
    }
    createCommonUpgrade(params, config)
    return #config
end

local function createNCDockUpgrade(params)
    -- 52227011=可派遣船只数量
    local buildInfo = params.buildInfo
    local level = buildInfo:getProperty('level')
    local control = Drequire('game.NightCity.control.NCTradeController'):getInstance()
    local nowCfg = control:getTradeItemByLevel(level)
    local nextCfg = control:getTradeItemByLevel(level+1)

    local para1Node = params['m_para1Node']
    local para1Name = para1Node:getChildByTag(1)
    local para1Num = para1Node:getChildByTag(2)
    local next1Num = para1Node:getChildByTag(3)
    
    para1Node:setVisible(true)
    para1Name:call('setString', getLang('52227011'))
    para1Num:call('setString', nowCfg.shipCount)
    next1Num:call('setString', getAddStr(nowCfg.shipCount, nextCfg.shipCount, false, true))

    return 1
end

local function createChurchUpgrade(params)
    local config = {
        {idx = 1, dialog = getLang('5000081'), percent = false, add = true}--5000081=天赋强化最高等级
    }
    createCommonUpgrade(params, config)
    return #config
end
NCBuildUpgradeNodePath = {
    ['453000'] = createNCHospitalUpgrade, -- 医院
    ['452000'] = createNCCampUpgrade, -- 营地
    ['454000'] = createNCDockUpgrade, -- 码头
    ['451000'] = createChurchUpgrade, --礼堂
}