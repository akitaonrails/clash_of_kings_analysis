local LanternBoxNewAni =
    class(
    "LanternBoxNewAni",
    function()
        return cc.Layer:create()
    end
)

local MAX_NUM = 5

function LanternBoxNewAni:create()
    local view = LanternBoxNewAni.new()
    if view:initView() then
        return view
    end
end

function LanternBoxNewAni:initView()
    self.candleAniTimeScale = 1
    self.boxAniTimeScale = 1
    CCLoadSprite:call("loadDynamicResourceByName", "lantern_box_new_face")
    -- if DynamicResourceController2:call("checkDynamicResource", "lantern_box_new_face") == false then
    --     return false
    -- end

    local sp = CCLoadSprite:call("createEmptySprite")
    self.bgSp = {
        sp = sp,
        setState = function(this, state)
            if state == "close" then
                this.sp:setSpriteFrame(CCLoadSprite:call("loadResource", "lantern_box_bg_dark.png"))
            else
                this.sp:setSpriteFrame(CCLoadSprite:call("loadResource", "lantern_box_bg_light.png"))
            end
        end
    }
    self:addChild(sp, 0)

    local boxNode = AvatarController:getInstance():createNodeByAvatarConfig("lantern_box_new_ani_baoxiang")
    self.boxAni = {
        ani = boxNode.animationObj,
        setState = function(this, state, callback)
            this.state = state
            -- Dprint("LanternBoxNewAni:boxAni, this.state=" .. this.state)
            if state == "close" then
                self.bgSp:setState("close")
                this.ani:setAnimation(0, "baoxiang", false)
                this.ani:setTimeScale(0)
                this.ani:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
            elseif state == "open" then
                self.bgSp:setState("light")
                this.ani:setAnimation(0, "baoxiang", false)
                this.ani:setTimeScale(self.boxAniTimeScale)
                this.ani:registerSpineEventHandler(
                    function()
                        this.ani:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
                        if this.state == "open" then
                            if callback then
                                callback()
                            end
                        end
                    end,
                    spEventType.SP_ANIMATION_COMPLETE
                )
            end
        end
    }
    self:addChild(boxNode, 3)
    self.lightAni = {}
    for i = 1, MAX_NUM do
        local node =
            AvatarController:getInstance():createNodeByAvatarConfig("lantern_box_new_ani_lazhu" .. i .. "_open")
        self.lightAni[i] = {
            ani = node.animationObj,
            setState = function(this, state, callback)
                this.state = state
                -- Dprint("LanternBoxNewAni:lightAni[" .. i .. "], this.state=" .. this.state)
                if state == "close" then
                    this.ani:setAnimation(0, "lazhu" .. i .. "_open", false)
                    this.ani:setTimeScale(0)
                    this.ani:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
                elseif state == "open" then
                    this.ani:setAnimation(0, "lazhu" .. i .. "_open", false)
                    this.ani:setTimeScale(self.candleAniTimeScale)

                    this.ani:registerSpineEventHandler(
                        function()
                            this.ani:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
                            if this.state == "open" then
                                this:setState("light")
                                if callback then
                                    callback()
                                end
                            end
                        end,
                        spEventType.SP_ANIMATION_COMPLETE
                    )
                elseif state == "light" then
                    this.ani:setAnimation(0, "lazhu" .. i .. "_loop", true)
                    this.ani:setTimeScale(self.candleAniTimeScale)
                    this.ani:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
                end
            end
        }
        if i == 3 then
            self:addChild(node, 1)
        elseif i == 4 then
            self:addChild(node, 2)
        else
            self:addChild(node, 4)
        end
    end

    self:resetAll()

    return true
end

function LanternBoxNewAni:lighten(endCallback)
    -- local function cb(last, index)
    --     Dprint("LanternBoxNewAni:lighten:cb last=" .. last .. ",index=" .. index)
    --     if last == 0 then
    --         self.boxAni:setState(
    --             "open",
    --             function()
    --                 self:resetAll()
    --                 if endCallback then
    --                     endCallback()
    --                 end
    --             end
    --         )
    --     else
    --         self:lightenSomeOne(cb)
    --     end
    -- end
    -- self:lightenSomeOne(cb)
    local actions = {}
    local interval = 0.4
    for i = 1, MAX_NUM do
        local playCandleAction =
            cc.CallFunc:create(
            function()
                self:lightenSomeOne()
            end
        )
        local delayAction = cc.DelayTime:create(interval)

        table.insert(actions, playCandleAction)
        table.insert(actions, delayAction)
    end

    local playBoxAction =
        cc.CallFunc:create(
        function()
            self.boxAni:setState(
                "open",
                function()
                    Dprint("LanternBoxNewAni: ani end")
                    if endCallback then
                        endCallback()
                    end
                end
            )
        end
    )
    local delayAction = cc.DelayTime:create(5)
    local resetAction =
        cc.CallFunc:create(
        function()
            self:resetAll()
        end
    )
    table.insert(actions, playBoxAction)
    table.insert(actions, delayAction)
    table.insert(actions, resetAction)
    local seqAction = cc.Sequence:create(actions)
    self:runAction(seqAction)
end

function LanternBoxNewAni:setLightenState(num)
    for i = 1, math.min(num, MAX_NUM) do
        self.lightAni[i]:setState("light")
    end
    for i = math.min(num, MAX_NUM) + 1, MAX_NUM do
        self.lightAni[i]:setState("close")
    end
    if num == MAX_NUM then
        self.boxAni:setState("open")
    else
        self.boxAni:setState("close")
    end
end

function LanternBoxNewAni:lightenSomeOne(callback)
    local arr = {}
    for i = 1, MAX_NUM do
        if self.lightAni[i].state == "close" then
            table.insert(arr, i)
        end
    end
    if #arr == 0 then
        self:resetAll()
        for i = 1, MAX_NUM do
            table.insert(arr, i)
        end
    end
    local n = math.random(1, #arr)
    self.lightAni[arr[n]]:setState(
        "open",
        function()
            if callback then
                callback(#arr - 1, arr[n])
            end
        end
    )
end

function LanternBoxNewAni:openBoxAni(endCallback)
    self.boxAni:setState(
        "open",
        function()
            Dprint("LanternBoxNewAni: box ani end")
            if endCallback then
                endCallback()
            end
        end
    )
end

function LanternBoxNewAni:resetAll()
    self:stopAllActions()
    self.boxAni:setState("close")
    for i = 1, MAX_NUM do
        self.lightAni[i]:setState("close")
    end
end

return LanternBoxNewAni
