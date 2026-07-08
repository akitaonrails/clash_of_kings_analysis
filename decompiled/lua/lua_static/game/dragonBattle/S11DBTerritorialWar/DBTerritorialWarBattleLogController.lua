--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         战斗日志控制器                                        *
 *                                                                                             *
 *        52525455={0}已被敌方占领                                                               *
 *        参数{0}显示为建筑名+坐标                                                                *
 *        点击消息直接前往对应的建筑                                                               *
 *        出现新消息时，老消息往下移，最新消息显示在最上面                                             *
 *        单屏显示5条                                                                           *
 *        可上下滑动查看历史消息，最多显示50条，可配置(data_config.xml|territorialWar|k2)             *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarBattleLogController = class("DBTerritorialWarBattleLogController")

 --[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBattleLogController:ctor()
    self.msgPool   = {}
    self.maxMsgNum = tonumber(CCCommonUtilsForLua:call( "getPropByIdGroup"
                                                      , "data_config"
                                                      , "territorialWar"
                                                      , "k2")) or 10
end

 --[[********************************************************************************************
 * addMsg -- 添加一条消息 添加消息后，发送数据更新通知                                                *
 *           如果消息池中的消息数量超过上限，则删除多余的消息，并总是将新消息加载第一个                     *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBattleLogController:addMsg(data)
    self:addMsgWithoutNotification(data)
    CCSafeNotificationCenter:postNotification( "DBTerritorialWarLogUpdate" )
end

 --[[********************************************************************************************
 * addMsgWithoutNotification -- 添加一条消息 添加消息后，不发送数据更新通知                           *
 *           如果消息池中的消息数量超过上限，则删除多余的消息，并总是将新消息加载第一个                     *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBattleLogController:addMsgWithoutNotification(data)
    if #self.msgPool >= self.maxMsgNum then 
        table.remove( self.msgPool, #self.msgPool )
    end
    table.insert( self.msgPool, 1, data )
end

 --[[********************************************************************************************
 * getAllMsg -- 获取当前所有的消息                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBattleLogController:getAllMsg()
    return self.msgPool
end

 --[[********************************************************************************************
 * clean -- 清除所有的消息                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBattleLogController:clean()
    self.msgPool = {}
end

return DBTerritorialWarBattleLogController