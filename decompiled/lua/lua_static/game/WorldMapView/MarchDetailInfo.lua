-- @Author: yanwei
-- @Date: 2022-11-02 11:57:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-11-02 11:57:32
-- 部队详情

local MarchDetailInfo = class('MarchDetailInfo')

function MarchDetailInfo:ctor()

end

function MarchDetailInfo:setMarchData(data)
    self.m_marchData = data
end

function MarchDetailInfo:getMemberData(ref)
    -- 单个人的信息
    local data = {}
    if ref.petDragon ~= nil then
		local tbl = ref.petDragon
		tbl.type = "dragon"
		data[#data + 1] = tbl
	end

	if ref.newGeneral ~= nil then
		local tbl = ref.newGeneral
		tbl.type = "newGeneral"
		data[#data + 1] = tbl
	end
    if not string.isNilOrEmpty(ref.formationTrain) and ref.formationTrain~="0"  then
        local tbl = {}
        tbl.type = 'formationTrain'
        tbl.formationTrain = ref.formationTrain
        data[#data + 1] = tbl
    end

    if not string.isNilOrEmpty(ref.battleBookUuid) then
        local tbl = {}
        tbl.type = 'battleBookUuid'
        tbl.battleBookUuid = ref.battleBookUuid
        data[#data + 1] = tbl
    end

	if ref.soldiers ~= nil then
		local tbl = ref.soldiers
		for i=1,#tbl do
			local subTbl = tbl[i]
			subTbl.type = "soldier"
			data[#data + 1] = subTbl
		end
	end
    data.info = ref
    return data
end

function MarchDetailInfo:getTroopInformation()
    -- 部队详情列表
    -- 判断车头 members 不包含外边，说明还在行军，外边是车头；
    -- members包含外边，说明已经到目的地，里边有leader是车头
    local res = {}
    if table.isNilOrEmpty(self.m_marchData) then
        return {}
    end

    local function insertRes(_data)
        for index = 1, #_data do
            if index%2 == 1 then
                local cellData = {}
                table.insert(res, cellData)
                if index == 1 then
                    cellData.name = _data.info.name
                    cellData.totalTroops = _data.info.totalTroops
                    cellData.first = true --第一个
                    cellData.leader = _data.info.leader
                end
                cellData.data = {}
                table.insert(cellData.data, _data[index])
                if index+1<=#_data then
                    table.insert(cellData.data, _data[index+1])
                end
            end
        end
    end

    local uid = self.m_marchData.uid
    local members = self.m_marchData.members or {}
    --判断车头
    local leaderData = nil
    local isInclude = false
    for i,v in ipairs(members) do
        if v.uid == uid then
            isInclude = true
        end
        if v.leader == '1' then
            leaderData = v
        end
    end
    if not isInclude then
        if #members>0 then
            self.m_marchData.leader = '1'
        end
        table.insert(members, self.m_marchData)
        if leaderData then
            leaderData.leader = nil
        end
    end
    --按兵多少排序
    table.sort(members, function(a, b)
        --车头
        if a.leader == '1' then
            return true
        end
        if b.leader == '1' then
            return false
        end
        --数量
        return tonumber(a.totalTroops)>tonumber(b.totalTroops)
    end)
    for i,v in ipairs(members) do
        insertRes(self:getMemberData(v))
    end

    return res
end

return MarchDetailInfo