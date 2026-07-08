--魔法学院
local MagicHouseBtn = class("MagicHouseBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function MagicHouseBtn:create(param)
    local btn = MagicHouseBtn.new(param)
    btn:initBtn()    
    return btn
end

function MagicHouseBtn:initBtn()
    local buildKey = self.param:valueForKey("buildKey"):intValue()
    local buildType = tostring(math.floor(buildKey / 1000))

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    -- 研究按钮
    self:addResearchBtn()

    if isMagicDrawOpen() then
        local isResOk = DynamicResourceController2:call("checkDynamicResource", "magic_face") 
                        and CCLoadSprite:call("loadDynamicResourceByName", "magic_face")
        self:addBtn({
            icon = isResOk and "choukaIcon.png" or "glft003.png",
            text = "176403",    --176403=魔法屋
            btnKey = "magichouse",
            needGuide = true,
            redpoint = checkMagicLuckyDrawTips(),
            callback = function ()
                self:hideSelf()

                local view = Drequire("game.magic.LuckDraw.MagicLuckDrawView").create()
                PopupViewController:call("addPopupInView", view)
                LogController:sendUserBehaviorEvent("building", 2, buildType, "magicHouse")
            end
        })
        
        if isMagicBookOpen() then
            self:addBtn({
                icon = isResOk and "modianIcon.png" or "glft003.png",
                text = "176404",    --176404=魔典
                btnKey = "magicBook",
                redpoint = checkMagicBookTips(),
                callback = function ()
                    self:hideSelf()
                    
                    local view = Drequire("game.magic.book.MagicBookView").create()
                    PopupViewController:call("addPopupInView", view)
                    LogController:sendUserBehaviorEvent("building", 2, buildType, "magicBook")
                end
            })

        end
    end

    self:addExtensionBtn()
end

-- 研究按钮
function MagicHouseBtn:addResearchBtn()
    self:addBtn({
        icon = "science_icon.png",
        text = "102275",    --102275=研究
        btnKey = "science",
        bindName = "403000_PUW_1",
        needGuide = true,
        callback = function ()
            self:hideSelf()
            
            ScienceController:call("getInstance"):setProperty("m_sBuildingKey", self.buildKey)
            
            local dict = CCDictionary:create() 
            dict:setObject(CCBool:create(self.guideIndexScience ~= nil), "isGuidEnter")
            dict:setObject(CCString:create("ScienceListView"), "name")
            LuaController:call("openPopViewInLua", dict)

            if isFunOpenByKey("new_science_guide") then
                if not FunBuildController:call("getInstance"):call("IsHaveRecordeByKey", "new_science_guide_done") then
                    FunBuildController:call("SendRecordeToServer", "new_science_guide_done")
                end
            else
                CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create(string.format("BU_%d_science", self.buildType)))
            end
            LogController:sendUserBehaviorEvent("building", 2, buildType, "research")
            self.guideIndexScience = nil
        end
    })
end

return MagicHouseBtn