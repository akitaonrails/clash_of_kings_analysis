local UserLockedController = class("UserLockedController")
function UserLockedController:getUserLockData()
    local function laFunc( dictTable, dict )
        if tonumber(dictTable.locked) == 1 then
            self.expireTime = dictTable.expireTime
            self:showUserLockView()
        end
    end
    local dict = CCDictionary:create()
    local cmd = Drequire("game.command.UsernameLockCmd").create("accountLock.getUnlockView", dict, laFunc)
    cmd:sendAndRelease()
end

function UserLockedController:showUserLockView()
    local view = Drequire("game.UsernameLock.UserLockedView"):create()
    view:setRemainTime(self.expireTime)
end

return UserLockedController
