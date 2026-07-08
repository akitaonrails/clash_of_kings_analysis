local AllianceMarkController = class("AllianceMarkController")
local _AllianceMarkController = _AllianceMarkController or nil
--------------------------------COMMAND START-----------------------------------------
--[[ * @t|AllianceRallyPoint.add|添加联盟标记
     * @p|type|int| 坐标类型
     * @p|target_point|int| 坐标
     * @p|msg|String| 坐标信息
     * @r| 空
--]]
local AllianceMarkPointCMD = class("AllianceMarkPointCMD", LuaCommandBase)
function AllianceMarkPointCMD:create(type,point,msg)
	local ret = AllianceMarkPointCMD.new()
	ret:initWithName("AllianceRallyPoint.add")
    ret:putParam("type", CCInteger:create(type))
    ret:putParam("target_point",CCInteger:create(point))
    ret:putParam("msg",CCString:create(msg))
	return ret
end

function AllianceMarkPointCMD:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	return true
end

--[[ * @t|AllianceRallyPoint.remove|删除联盟标记
     * @p|id|int| 标记的id
     * @r| 空
]]
local AllianceDeletePointCMD = class("AllianceDeletePointCMD", LuaCommandBase)
function AllianceDeletePointCMD:create(id)
	local ret = AllianceDeletePointCMD.new()
	ret:initWithName("AllianceRallyPoint.remove")
    ret:putParam("id", CCInteger:create(id))
	return ret
end

function AllianceDeletePointCMD:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	return true
end
--------------------------------COMMAND END---------------------------------------------

function AllianceMarkController.getInstance()
    if nil == _AllianceMarkController then
        _AllianceMarkController = AllianceMarkController.new()
    end
    return _AllianceMarkController
end

function AllianceMarkController:ctor()
    self.rallyInfo = {}
    self.alliance_territory = 0 --标记数量上限
end

function AllianceMarkController:purge()
    if _AllianceMarkController then
        _AllianceMarkController = nil
    end
end

--标记数量上限
function AllianceMarkController:initConfigData( dataConfig )    
    if dataConfig then
        local data = dataConfig:objectForKey('alliance_territory_config')
        if data then
            self.alliance_territory = tonumber(data:valueForKey("k1"):getCString())
        end
    end
end

--登录上来后的联盟标记点的信息处理
--多个点信息
function AllianceMarkController:initPointInfo( dict )
    local tbl = arrayToLuaTable(dict)
    for k,v in pairs(tbl or {}) do
        table.insert( self.rallyInfo, {type=tonumber(v.type),point=tonumber(v.point),msg=v.msg})
    end
    -- dump(self.rallyInfo,"hxq initPointInfo self.rallyInfo is")
end

--刷新一个标记点后推送信息
function AllianceMarkController:setPointInfo( dict )
    if nil == dict then return end
    local pointInfo = dictToLuaTable(dict)
    local _pos = tonumber(pointInfo.point)
    local _type = tonumber(pointInfo.type)
    local _msg = pointInfo.msg
    local selfUid = utils.getSelfUid()

    for k,v in pairs(self.rallyInfo) do
        if v.type == _type then
            table.remove( self.rallyInfo, k)
            break
        end
    end

    if nil == pointInfo.remove then   --增加标记点
        table.insert(self.rallyInfo,{type=_type,msg = _msg,point = _pos})
        if pointInfo.uid == nil or pointInfo.uid == selfUid then
            self:sendMarkAddMessage(_type, _pos, _msg)
        end
    end
end

function AllianceMarkController:sendMarkAddMessage(type, pos, msg)
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") then
        local mineUid = playerInfo:getProperty("uid")
        local myAllianceId = playerInfo:call("getAllianceId")

        local dialog = "6912001" -- 6912001=联盟标记了坐标{0}{1}
        local realPoint = WorldController:call("getPointByIndex", tonumber(pos))
        if msg ~= "" then
            msg = string.format("(%s)", msg)
        end

        local param = 
        {
            key = "AllianceMarkAdd",
            uid = mineUid,
            index = pos,
        }
        --回调参数
        local json = require("CommonLib.dkjson")
        local paramStr = json.encode(param)
    
        local tData = {
            channelType = 1,
            channelId = myAllianceId,
            content = dialog,
            post = 39,
            extra = 
            {
                sourceType = 1,
                isShowHorn = 0,
                isSelfCanClick = 1,
                recordClickStatu = 0,
                bubbleImageName = "https://cok-chat-asset.elex-tech.net/100001/image/bubble/godgift/chat_bubble_god_gift_{isSelfMessage}_normal_v1.9.png",
                
                contentInfo = 
                {
                    contentType = 2,
                    textColor = "#b5602d",
                    clickInfo =
                    {
                        jumpType = 1,
                        param = paramStr,
                    },
                    replaceWords = 
                    {
                        {
                            content = CC_ITOA(realPoint.x)..":"..CC_ITOA(realPoint.y),
                            contentType = 1,
                            color = "#0000ff",
                            underlineColor = "#0000ff",
                            clickInfo =
                            {
                                jumpType = 1,
                                param = paramStr,
                            },
                        },
                        {
                            content = msg,
                            contentType = 1,
                            color = "#0000ff",
                            underlineColor = "#0000ff",
                            clickInfo =
                            {
                                jumpType = 1,
                                param = paramStr,
                            },
                        },
                    }
                }
            }
        }
    
        require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681118"))
    else
        CCCommonUtilsForLua:call("flyText", getLang("111138"));
    end
end

--2019新版聊天消息回调
function AllianceMarkController:handleClickMessage(pData)
    local shareKey = pData.key
    local index = pData.index
    if shareKey and index then
        if isCrossServerNow() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        else
            PopupViewController:call("forceClearAll", true)
            if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
                local point = WorldController:call("getPointByIndex", index)
                WorldMapView:call("gotoTilePoint", point)
                WorldMapView:call("openTilePanel", index)
            else
                SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
            end
        end
    end
end

--新增标记点
function AllianceMarkController:markPointByParams(type,pos,msg)
    if nil == type or nil == pos or nil == msg then
        return 
    end
    local now = getTimeStamp()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")

    local cmd = AllianceMarkPointCMD:create(type,pos,msg)
    cmd:send()
end

--删除标记点
function AllianceMarkController:deleteRallyPointById(type)
    if nil == type then
        return
    end
    local now = getTimeStamp()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    
    local cmd = AllianceDeletePointCMD:create(type)
    cmd:send()
end

--检查该点是否已经被标记 否：-1 是：对应类型
function AllianceMarkController:checkIsRallyPointByPos(pos)    
    local cityInfo = WorldController:call("getCityInfoByIndex", pos)
    local parentCityIndex = cityInfo:getProperty("parentCityIndex")
    local cur_pos = nil
    if parentCityIndex > -1 then
        cur_pos =  WorldController:call('getPointByIndex', parentCityIndex)    
    end
    for k,v in pairs(self.rallyInfo) do
        if cur_pos then
            local rally_pos = WorldController:call('getPointByIndex', v.point) 
            if cc.pGetDistance(cur_pos,rally_pos) < 2 then
                return v.type
            end
        else
            if v.point == pos then
                return v.type
            end
        end
    end
    return -1
end

--根据点获取类别信息
function AllianceMarkController:getPointTypeByPos(pos)
    local cityInfo = WorldController:call("getCityInfoByIndex", pos)
    local parentCityIndex = cityInfo:getProperty("parentCityIndex")
    local cur_pos = nil
    if parentCityIndex > -1 then
        cur_pos =  WorldController:call('getPointByIndex', parentCityIndex)    
    end
    for k,v in pairs(self.rallyInfo) do
        if cur_pos then
            local rally_pos = WorldController:call('getPointByIndex', v.point) 
            if cc.pGetDistance(cur_pos,rally_pos) < 2 then
                return v.type
            end
        else
            if v.point == pos then
                return v.type
            end
        end
    end
    return nil
end

--检查是否已达标记数量上限
function AllianceMarkController:checkCanMarkNewPoint()    
    local nowPointNums = #self.rallyInfo
    return nowPointNums < self.alliance_territory
end

return AllianceMarkController