--pve lua控制类
local PVEMapCtl = class("PVEMapCtl")
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")

local _PVEMapCtlInstance = nil

function PVEMapCtl.getInstance()
    if not _PVEMapCtlInstance then
        _PVEMapCtlInstance = PVEMapCtl.new()
    end
    return _PVEMapCtlInstance
end
function PVEMapCtl:ctor()
    self.buildDonateNum = 0
    self.miniBuildList = {}
    self.miniUserList = {}
   
end
--,pve.world.get.detail返回dstMarchSize表示往这个点发往行军数量
function PVEMapCtl:showMarchSecondConfim(dstMarchSize,confirmFunc)
    local text = getLang("52630798",dstMarchSize)
   
    local function cancel()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630799"))
    end
    local view = YesNoDialog:show(text, confirmFunc,nil,nil,cancel)
    YesNoDialog:showCancelButton(view)
end
function PVEMapCtl:reqPointDetail(index)
 
	utils.requestServer( 'pve.world.get.detail', {{"point",CCInteger:create(index)}}, nil, function ( tbl )
		--dump(tbl,"pve.world.get.detail----", 10)
       
		gNotifierCenter:trigger("MSG_PVE_WORLD_GET_DETAIL",tbl)
    end ,nil)
end
--集结踢人
function PVEMapCtl:reqTeamKick(teamId,uid)
  
	utils.requestServer( 'pveTeam.kick', {{"teamId",CCString:create(teamId)},{"kickUid",CCString:create(uid)}}, nil, function ( tbl )
		dump(tbl,"pveTeam.kick", 10)
        local data = {uid = uid}
        data.type = 4
        gNotifierCenter:trigger("MSG_PVE_TEAM_PUSH",data)
    end ,nil)
end

-- 集结复制
function PVEMapCtl:reqTeamClone()
	utils.requestServer( 'pveTeam.clone', nil, nil, function ( tbl )
		dump(tbl,"pveTeam.clone", 10)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52631207"))
    end ,nil)
end

function PVEMapCtl:reqTeamLeave(teamId,uid)
  
	utils.requestServer( 'pveTeam.leave', {{"teamId",CCString:create(teamId)}}, nil, function ( tbl )
		dump(tbl,"pveTeam.kick", 10)
        local data = {uid = uid}
        data.type = 3
        gNotifierCenter:trigger("MSG_PVE_TEAM_PUSH",data)
    end ,nil)
end
--集结解散
function PVEMapCtl:reqTeamDismiss(teamId)
  utils.requestServer( 'pveTeam.dismiss', {{"teamId",CCString:create(teamId)}}, nil, function ( tbl )
	end ,nil)
end
--治疗完成
function PVEMapCtl:reqHealFinish()
    utils.requestServer('pveHeal.finish', {}, nil, function ( tbl )
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630538",tbl.troops))
    end ,nil)
end
--PVE c++调lua 处理
function PVEMapCtl:to_do_action(dict)
    local action = dict:objectForKey("action"):getCString()
   
	if action == 'init_pve_gameui_node' then
        local parent =  dict:objectForKey("parent")
        tolua.cast(parent, "cc.Node")

        local view = Drequire("game.PVE2023.PVEGameUINode"):create(parent:getContentSize())
        parent:addChild(view)
    end
end

function PVEMapCtl:pointTypeIsMeditation(pointType)
    return pointType == WorldCityType.PVE2023_MEDITATION_1
        or pointType == WorldCityType.PVE2023_MEDITATION_2
        or pointType == WorldCityType.PVE2023_MEDITATION_3
        or pointType == WorldCityType.PVE2023_MEDITATION_4
        or pointType == WorldCityType.PVE2023_MEDITATION_5
end

function PVEMapCtl:getPVEConfig()
    if not self.config then
        self.config = require("game.PVE2023.PVEConfig"):create()
    end
    return  self.config
end
function PVEMapCtl:purge()
    _PVEMapCtlInstance = nil
end
--资源是否群不下载完成
function PVEMapCtl:isResOK()
    for i,resName in ipairs(PVEMapConst.RES) do
        local isOk = DynamicResourceController2:call("checkDynamicResource", resName)
        if not isOk then
            return false
        end
    end
    return true
end

-- pve小地图数据
function PVEMapCtl:getMiniMapData()
	utils.requestServer( 'pve.world.get.mini.data', nil, nil, function ( tbl )
		-- dump(tbl,"pve.world.get.mini.data----", 10)
        self:parseMiniMapData(tbl)
		
    end ,nil)
end

function PVEMapCtl:parseMiniMapData(tbl)
    if not table.isNilOrEmpty(tbl.buildList) then
        self.miniBuildList = {}
    end

    if not table.isNilOrEmpty(tbl.userList) then
        self.miniUserList = {}
    end
    for k, v in ipairs(tbl.buildList or {}) do
        self.miniBuildList[v.pointId] = v
    end

    for k, v in ipairs(tbl.userList or {}) do
        self.miniUserList[v.pointId] = v
    end

    gNotifierCenter:trigger("PVEMiniMapView:updateData")
end

function PVEMapCtl:getMiniMapBuildData()
    return self.miniBuildList
end

function PVEMapCtl:getMiniMapUserData()
    return self.miniUserList
end

function PVEMapCtl:getMiniMapFogData()
    local instance =  PVEMapController:call("getInstance")
    local fogArr = instance:call("getFogArray")
    local fogTbl = arrayToLuaTable(fogArr)
    return fogTbl
end

function PVEMapCtl:updatePVEMiniMap(data)
    if data.isUser then
        self.miniUserList[data.pointId] = data
    else
        self.miniBuildList[data.pointId] = data
    end
end

function PVEMapCtl:updatePVEPointDonate(data)
    gNotifierCenter:trigger("MsgUpdatePVEPointDonate", data)
end

function PVEMapCtl:getMiniMapBuildConfig()
    if not self.miniMapConfig then
        if self.config then
            self.miniMapConfig = self.config:getSettingConfig("mini_map_build")
        else
            self.miniMapConfig = self:getPVEConfig():getSettingConfig("mini_map_build")
        end
    end
    return self.miniMapConfig
end

function PVEMapCtl:getMiniBuildUseType(showType, arr)
    local useType = showType
    for k, v in ipairs (arr or {}) do
        if v == showType then
            return useType
        elseif string.find(v, ",") then
			local typeTbl = string.split(v, ",")
			for key, value in ipairs(typeTbl) do
				if value == showType then
                    useType = typeTbl[1]
                    return useType
                end
			end
        end
    end
    return useType
end


function PVEMapCtl:getPVERankConfig()
    if not self.PVERankConfig then
        self.PVERankConfig = {}
        local xmlData = luaXmlController:getGroupByKey("luaxml_pve_rank")
        local cloneData = luaXmlController:getCloneLuaXml(xmlData)
        for k,v in pairs(cloneData) do
            v.monsterIdArr = string.split(v.monsterIds, ";")
            table.insert(self.PVERankConfig, v)
        end
        table.sort(self.PVERankConfig, function(a, b)
            return atoi(a.type) < atoi(b.type)
        end)
    end
    return self.PVERankConfig
end

function PVEMapCtl:monsterHasRank(monsterId)
    if not self.PVERankConfig then
        self:getPVERankConfig()
    end

    for k, v in ipairs(self.PVERankConfig) do
        for _, value in ipairs(v.monsterIdArr or {}) do
            if value == monsterId then
                return true
            end
        end
    end
    return false
end

-- pve boss排行榜
function PVEMapCtl:getMonsterRankData(rankType, monsterIds, monsterConfig)
	local rp= {
        {"type",CCInteger:create(rankType)},
        {"monsterId",CCString:create(monsterIds)},
    }
    utils.requestServer( 'pveRank.pveRank', rp, nil, function ( tbl )
        local params = {
            showType = 2,
            rankType = rankType,
            monsterConfig = monsterConfig,
            rankData = tbl,
        }
       local view =  Drequire("game.PVE2023.PVEMapPoint.PVEMonsterRankView"):create(params)
       if view then
           PopupViewController:addPopupView(view)
       end
    end ,nil, function(tbl)
        -- CCCommonUtilsForLua:call("flyHint", "", "", _lang("52630740"))
    end)
end

function PVEMapCtl:setFlagIcon(node, ids, config)
    node:removeAllChildren()
    for i,id in ipairs(ids) do
        local tagConfig =  config:getTagConfig(id)
        if tagConfig then
            local tmpNode = cc.Node:create()
            local bg1 = CCLoadSprite:createSprite("PVE_S3_bossxinxiBG2.png")
            local bg2 = CCLoadSprite:createSprite("PVE_S3_iconBG.png")
            local pic = CCLoadSprite:createSprite((tagConfig.icon or "")..".png")
            local lbl = cc.Marquee:createFull(getLang(tagConfig.name or ""), {x=0, y=0, width=160, height=20}, 16, 8, cc.MARQUEE_STYLE_LEFT, ccc3(255, 227, 131), cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
            lbl:setPositionX(-20)
            lbl:setPositionY(-10)
            tmpNode:addChild(bg1)
            tmpNode:addChild(bg2)
            tmpNode:addChild(pic)
            tmpNode:addChild(lbl)
            bg2:setPositionX(-50)
            pic:setPositionX(-50)
            tmpNode:setPositionY(50*(1 - i))
            node:addChild(tmpNode)
            CCCommonUtilsForLua:call("setSpriteMaxSize",bg2, 50, true)
            CCCommonUtilsForLua:call("setSpriteMaxSize",pic, 40, true)

            local tipsView = Drequire("commonView.commonTouchTipsView").new({
                showName = "",
                showContent = getLang(tagConfig.desc),
                iconNode = bg1,
                touchSize = bg1:getContentSize(),
            })
            bg1:addChild(tipsView)
        end
    end
end

return PVEMapCtl
