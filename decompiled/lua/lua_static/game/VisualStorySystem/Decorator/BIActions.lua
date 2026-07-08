--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         BI 装饰器                                            *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

 local BIActions = class("BIActions")

 --[[********************************************************************************************
  * areaC -- 发送bi统计                                                                          *
  *                                                                                             *
  * PARMA:                                                                                      *
  *       config:   要发送的bi统计信息                                                             *
  *       callback: 完成后的回调                                                                  *
  *                                                                                             *
  * config 格式详解                                                                              *
  *        key;value                                                                            *
  *        key   必须包含                                                                        *
  *        value 可以不包含，如果有，则发送 flag=value                                              *
  *                                                                                             *
  *=============================================================================================]]
 function BIActions:SendC(config, callback)
    local datas = string.split(config.origin.param, ";")
    if datas[2] == nil then 
        LogController:sendBiEvent(datas[1])
    else
        LogController:sendBiEvent(datas[1], {flag = datas[2]})
    end
 
    callback(config)
 end

 return BIActions