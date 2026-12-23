using Microsoft.SqlServer.Server;
using System;
using System.Data.SqlTypes;
using System.IO;

[Serializable]
[SqlUserDefinedType(Format.UserDefined, MaxByteSize = 512)]
public struct passport_clr : INullable, IBinarySerialize
{
    private bool isNull;

    public string Series;
    public string Number;
    public string IssuedBy;
    public DateTime IssueDate;
    public string IdentificationNumber;
    public string Nationality;

    public bool IsNull
    {
        get { return isNull; }
    }

    public static passport_clr Null
    {
        get
        {
            passport_clr p = new passport_clr();
            p.isNull = true;
            return p;
        }
    }

    public override string ToString()
    {
        if (IsNull)
            return "NULL";

        return $"{Series}|{Number}|{IssuedBy}|{IssueDate:yyyy-MM-dd}|{IdentificationNumber}|{Nationality}";
    }

    public static passport_clr Parse(SqlString s)
    {
        if (s.IsNull || string.IsNullOrWhiteSpace(s.Value))
            return Null;

        string[] parts = s.Value.Split('|');
        if (parts.Length != 6)
            throw new ArgumentException("Формат: Series|Number|IssuedBy|yyyy-MM-dd|IdentificationNumber|Nationality");

        passport_clr p = new passport_clr();
        p.isNull = false;
        p.Series = parts[0];
        p.Number = parts[1];
        p.IssuedBy = parts[2];
        p.IssueDate = DateTime.Parse(parts[3]);
        p.IdentificationNumber = parts[4];
        p.Nationality = parts[5];

        return p;
    }

    public void Read(BinaryReader r)
    {
        isNull = r.ReadBoolean();
        if (isNull) return;

        Series = r.ReadString();
        Number = r.ReadString();
        IssuedBy = r.ReadString();
        IssueDate = DateTime.FromBinary(r.ReadInt64());
        IdentificationNumber = r.ReadString();
        Nationality = r.ReadString();
    }

    public void Write(BinaryWriter w)
    {
        w.Write(isNull);
        if (isNull) return;

        w.Write(Series ?? "");
        w.Write(Number ?? "");
        w.Write(IssuedBy ?? "");
        w.Write(IssueDate.ToBinary());
        w.Write(IdentificationNumber ?? "");
        w.Write(Nationality ?? "");
    }
}