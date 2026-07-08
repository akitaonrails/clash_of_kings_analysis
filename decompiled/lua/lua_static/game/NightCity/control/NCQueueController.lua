-- @Author: yanwei
-- @Date: 2021-05-14 15:48:50
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-14 15:48:50
-- 队列的处理类
local NCQueueController = class('NCQueueController')

local _queueControlInst = nil
function NCQueueController:getInstance()
    if not _queueControlInst then
        _queueControlInst = NCQueueController.new()
        guiCommonGlobal.controllerAutoPurge(_queueControlInst)
    end
    return _queueControlInst
end

function NCQueueController:purge()
    _queueControlInst = nil
end

return NCQueueController