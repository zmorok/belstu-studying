using System;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

[Serializable]
[SqlUserDefinedAggregate(Format.Native)]
public struct avg_clr
{
    private int count;
    private double sum;
    private double min;
    private double max;
    private bool hasValue;

    public void Init()
    {
        count = 0;
        sum = 0.0;
        min = 0.0;
        max = 0.0;
        hasValue = false;
    }

    public void Accumulate(SqlDouble value)
    {
        if (value.IsNull)
            return;

        double v = value.Value;

        if (!hasValue)
        {
            min = v;
            max = v;
            hasValue = true;
        }
        else
        {
            if (v < min) min = v;
            if (v > max) max = v;
        }

        sum += v;
        count++;
    }

    public void Merge(avg_clr group)
    {
        if (!group.hasValue)
            return;

        if (!hasValue)
        {
            min = group.min;
            max = group.max;
            hasValue = true;
        }
        else
        {
            if (group.min < min) min = group.min;
            if (group.max > max) max = group.max;
        }

        sum += group.sum;
        count += group.count;
    }

    public SqlDouble Terminate()
    {
        if (!hasValue || count < 3) return SqlDouble.Null;

        double result = (sum - min - max) / (count - 2);
        return new SqlDouble(result);
    }
}